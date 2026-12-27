package Translator.Target

import Translator.IR.*
import scala.collection.mutable

class Promela extends TargetTranslator {
  private val indent = "  "
  private val MaxMessageTypes = 255
  private var processNames = Set.empty[String]

  // SPIN treats init and proctype names as process tokens even in label positions
  private def labelName(label: String): String =
    if label == "init" || processNames(label) then s"TVLx_label_$label" else label

  private def dispatcher(id: Int): String = s"TVLx_dispatch_$id"
  private def branchPc(actor: String, fork: Int, arm: Int): String =
    s"${getSchedVarName(fork, arm)}_TVLx_$actor"

  private var finishedProperties: List[String] = List.empty[String]
  override def getFinishingProperty: String =
    if (!isPropEnabled("FinishingProperty") || finishedProperties.isEmpty) ""
    else "ltl FinishingProperty { <>(" + finishedProperties.mkString(s" && ") + ") }"
  override def getMsgDeliveredProperty: String =
    if !isPropEnabled("MsgDeliveredProperty") then ""
    else if channels.isEmpty then "ltl MsgDeliveredProperty { true }"
    else "ltl MsgDeliveredProperty { []<> (TVLx_deliveryRemaining <= 0) }"

  // A run can observe any one enqueue. Its queue position reaches zero exactly when that copy is received
  private val deliveryMonitor =
    """chan TVLx_deliveryQueue;
      |int TVLx_deliveryRemaining = -1;
      |
      |inline TVLx_sent(q) {
      |  if
      |  :: skip
      |  :: TVLx_deliveryRemaining < 0 ->
      |     TVLx_deliveryQueue = q;
      |     TVLx_deliveryRemaining = len(q)
      |  fi
      |}
      |
      |inline TVLx_received(q) {
      |  if
      |  :: TVLx_deliveryRemaining > 0 && TVLx_deliveryQueue == q -> TVLx_deliveryRemaining--
      |  :: else -> skip
      |  fi
      |}
      |
      |""".stripMargin

  private def recordSend(channel: String): String =
    if isPropEnabled("MsgDeliveredProperty") then s"TVLx_sent($channel); " else ""

  private def recordReceive(channel: String): String =
    if isPropEnabled("MsgDeliveredProperty") then s"TVLx_received($channel); " else ""
  private var channels: List[String] = List.empty[String]
  override def getValidityProperty: String =
    if (!isPropEnabled("ValidityProperty")) ""
    else if channels.isEmpty then "ltl ValidityProperty { true }"
    else
      val sb = new StringBuilder()
      sb.append(s"ltl ValidityProperty { [](${finishedProperties.mkString(s" && ")} -> (")
      channels.foreach { chan =>
        sb.append(s"len($chan) == 0 && ")
      }
      sb.setLength(sb.length - 4)
      sb.append(")) }")
      sb.toString()

  override def translate(actors: mutable.Map[String, mutable.Map[Int, IRInstruction]]): String = {
    val sb = new StringBuilder()
    processNames = actors.keySet.toSet
    val actorNames = processNames.toList.sorted
    finishedProperties = actorNames.map(name => s"(${name}_finished == true)")
    sb.append("/* Automatically generated file, do not edit! */\n\n")

    val channelMessages = collectChannelMessages(actors.values.flatMap(_.values)).map { (queue, message) =>
      (getChannelName(queue), getMsgName(message))
    }
    // Define all messages
    val messages = channelMessages.map(_._2).distinct
    if messages.size > MaxMessageTypes then
      throw new IllegalArgumentException(
        s"Promela mtype requires ${messages.size} distinct messages, exceeding the limit of $MaxMessageTypes")
    sb.append("/* Message Types */\n")
    if (messages.nonEmpty)
      sb.append("mtype = { " + messages.mkString(", ") + " };\n\n")

    // Create all required channels
    sb.append("/* Channels */\n")
    channels = channelMessages.map(_._1).distinct
    // Promela's [0] is a rendezvous channel, so when capacity is set to zero, sends are disabled below and the queues stay empty
    val bufferSize = if channelSizeLimit == 0 then 1 else channelSizeLimit
    channels.foreach { channel =>
      sb.append(s"chan $channel = [$bufferSize] of { mtype };\n")
    }
    sb.append("\n")

    if isPropEnabled("MsgDeliveredProperty") && channels.nonEmpty then sb.append(deliveryMonitor)

    indexInstructions(actors)
    actorNames.foreach { actor =>
      val instructions = actors(actor)
      val initiallyFinished = instructions.valuesIterator.filterNot(isParallel).minByOption(_.id).forall(_.isInstanceOf[IREnd])
      sb.append(s"bool ${actor}_finished = $initiallyFinished;\n")
      // Global PCs let temporal properties observe all branches of the actor
      collectSchedVars(actors(actor).values).foreach { (fork, starts) =>
        starts.zipWithIndex.foreach { (start, i) =>
          sb.append(s"int ${branchPc(actor, fork, i + 1)} = $start;\n")
        }
      }
    }

    // Actors
    actorNames.foreach { actorName =>
      sb.append(translateActor(actorName, actors(actorName)))
      sb.append("\n")
    }

    sb.toString()
  }

  // SPIN collapses goto chains and rejects an unconditional self-loop, even for a legal idle actor
  // Follow only effect-free edges and keep each skip observable, or each jump in a goto-only cycle
  private def idleLoopSteps(instructions: collection.Map[Int, IRInstruction], resetTargets: Set[Int]): Set[Int] = {
    val edges = instructions.valuesIterator.filterNot(isParallel).collect {
      case s: IRSkip => s.id -> s.next
      case j: IRJump if !resetTargets.contains(j.target) => j.id -> j.target
    }.toMap
    val visited = mutable.Set.empty[Int]
    val steps = Set.newBuilder[Int]
    for start <- edges.keysIterator if !visited(start) do
      val path = mutable.LinkedHashSet.empty[Int]
      var pc = start
      while edges.contains(pc) && visited.add(pc) do
        path += pc
        pc = edges(pc)
      if path.contains(pc) then
        val cycle = path.iterator.dropWhile(_ != pc).toList
        val skips = cycle.filter(id => instructions(id).isInstanceOf[IRSkip])
        steps ++= (if skips.nonEmpty then skips else cycle)
    steps.result()
  }

  private def translateActor(name: String, instructions: mutable.Map[Int, IRInstruction]): String = {
    val sb = new StringBuilder()
    // LTL observes the initial positions of all actors before the first transition
    sb.append(s"active proctype $name() {\n")
    val resets = resetsByExit(instructions.values)
    val idleSteps = idleLoopSteps(instructions, resets.keySet)
    def resetScope(exit: Int): String =
      resets.getOrElse(exit, Nil).map { (variable, initial) => s"$variable = $initial; " }.mkString
    // Publish completion in the step that consumes the last source instruction
    def completesOnEntry(target: Int): Boolean =
      instructions.get(target).exists(i => i.isInstanceOf[IREnd] && !isParallel(i))
    def finishOnEntry(target: Int): String =
      if completesOnEntry(target) then s"${name}_finished = true; " else ""

    collectGuardVars(instructions.values).toList.sorted.foreach { (v, n) =>
      sb.append(indent + s"int $v = $n;\n")
    }

    val actorLabels = userLabels.getOrElse(name, Map.empty)
    val sorted = instructions.values.toList.sortBy(_.id)
    sorted.filterNot(isParallel).foreach { instr =>
      val id = instr.id
      actorLabels.iterator.collect { case (label, `id`) => label }.toList.sorted.foreach { l => sb.append(s"${labelName(l)}:\n") }
      sb.append(s"L_$id: ")
      instr match {
        case IRQueuePush(_, _, _, next, q, msg) =>
          if channelSizeLimit == 0 then sb.append("false;\n")
          else
            val channel = getChannelName(q)
            val message = getMsgName(msg)
            sb.append(s"atomic { $channel ! $message; ${recordSend(channel)}${finishOnEntry(next)}};\n")
            sb.append(s"goto L_$next\n")

        case IRQueuePop(_, _, _, next, q, msg) =>
          val channel = getChannelName(q)
          val message = getMsgName(msg)
          sb.append(s"atomic { $channel ? $message; ${recordReceive(channel)}${finishOnEntry(next)}};\n")
          sb.append(s"goto L_$next;\n")

        case IRJump(_, _, _, target) =>
          val effects = resetScope(target) + finishOnEntry(target)
          if effects.nonEmpty then sb.append(s"atomic { $effects}; ")
          else if idleSteps(id) then sb.append(s"(!${name}_finished); ")
          sb.append(s"goto L_$target;\n")

        case IRJumpGuard(_, _, _, next, guardVar, target, _) =>
          sb.append(indent + "if\n")
          sb.append(indent * 2 + s":: atomic { $guardVar > 0 -> $guardVar = $guardVar - 1; ${finishOnEntry(target)}}; goto L_$target;\n")
          sb.append(indent * 2 + s":: atomic { $guardVar == 0 -> ${resetScope(next)}${finishOnEntry(next)}}; goto L_$next;\n")
          sb.append(indent + "fi;\n")

        case IRChoice(_, _, _, branches) =>
          sb.append("if\n")
          branches.foreach { b =>
            val guard = if completesOnEntry(b) then s"${name}_finished = true" else "true"
            sb.append(indent * 2 + s":: $guard -> goto L_$b;\n")
          }
          sb.append(indent + "fi;\n")

        case branch: IRBranch =>
          sb.append("atomic {\n" + indent + "if\n")
          branch.cases.foreach { c =>
            val channel = getChannelName(c.queueName)
            val message = getMsgName(c.msg)
            sb.append(indent + s":: $channel ? $message ->\n")
            sb.append(indent * 2 + s"${recordReceive(channel)}${finishOnEntry(c.bodyStart)}goto L_${c.bodyStart};\n")
          }
          branch.otherwise.foreach { target =>
            sb.append(indent + s":: ${noMatchingHead(branch)} -> ${finishOnEntry(target)}goto L_$target;\n")
          }
          sb.append(indent + "fi;\n}\n")

        case IRSkip(_, _, _, next) =>
          if completesOnEntry(next) then sb.append(s"${name}_finished = true; ")
          else if idleSteps(id) then sb.append(s"(!${name}_finished); ")
          else sb.append("skip; ")
          sb.append(s"goto L_$next\n")

        case block: IRParallelExec =>
          emitParallel(sb, name, instructions, block, resetScope, finishOnEntry)

        case _: IRParallelEnd => throw new IllegalArgumentException(s"parallel end $id outside a branch")

        case IREnd(_, _, _) =>
          sb.append(s"goto L_END_ACTOR_$name\n")
      }
    }

    sb.append(s"L_END_ACTOR_$name: skip;\n")
    sb.append("}\n")
    sb.toString()
  }

  private def noMatchingHead(branch: IRBranch): String = {
    val matches = branch.cases.map(c => s"${getChannelName(c.queueName)} ? [${getMsgName(c.msg)}]")
    if matches.isEmpty then "true" else matches.mkString("!(", " || ", ")")
  }

  private def emitParallel(sb: StringBuilder, actor: String, instructions: collection.Map[Int, IRInstruction],
                           block: IRParallelExec, resetScope: Int => String, finishOnEntry: Int => String): Unit = {
    val branches = block.branches.zipWithIndex.map { (start, i) =>
      val pc = branchPc(actor, block.id, i + 1)
      (pc, start, branchInstructions(instructions, start, block.breakExit))
    }
    sb.append("atomic {\n")
    branches.zipWithIndex.foreach { case ((pc, start, _), i) =>
      val marker = if i == 0 then s" /* TVL step L_${block.id} */" else ""
      sb.append(indent + s"$pc = $start;$marker\n")
    }
    if branches.isEmpty then sb.append(indent + s"skip; /* TVL step L_${block.id} */\n")
    sb.append(s"}; /* TVL end step */\n${dispatcher(block.id)}:\ndo\n")

    // The guard carries the IR edge for source traces, including choices with identical guards
    def option(id: Int, next: Option[Int], guard: String, action: String): Unit = {
      val edge = next.fold(s"L_$id")(n => s"L_$id -> L_$n")
      sb.append(indent + ":: atomic {\n")
      sb.append(indent * 2 + s"($guard) -> /* TVL step $edge */\n")
      sb.append(indent * 2 + action + "\n")
      sb.append(indent + "} /* TVL end step */\n")
    }

    branches.foreach { (pc, _, nodes) =>
      nodes.foreach { instr =>
        val at = s"$pc == ${instr.id}"
        def step(target: Int, guard: String = "", effect: String = ""): Unit = {
          val enabled = if guard.isEmpty then at else s"$at && $guard"
          val move = if target == block.breakExit then s"goto L_$target;" else s"$pc = $target;"
          option(instr.id, Some(target), enabled, effect + resetScope(target) + finishOnEntry(target) + move)
        }
        def receive(q: String, m: String, next: Int): Unit = {
          val channel = getChannelName(q)
          val message = getMsgName(m)
          step(next, s"$channel ? [$message]", s"$channel ? $message; " + recordReceive(channel))
        }
        instr match {
          case IRQueuePush(_, _, _, next, q, m) =>
            val channel = getChannelName(q)
            val message = getMsgName(m)
            step(next, s"len($channel) < $channelSizeLimit", s"$channel ! $message; " + recordSend(channel))
          case IRQueuePop(_, _, _, next, q, m) => receive(q, m, next)
          case IRJump(_, _, _, target) => step(target)
          case IRJumpGuard(_, _, _, next, counter, target, _) =>
            step(target, s"$counter > 0", s"$counter = $counter - 1; ")
            step(next, s"$counter == 0")
          case IRChoice(_, _, _, alternatives) =>
            alternatives.foreach(target => step(target))
          case branch: IRBranch =>
            branch.cases.foreach(c => receive(c.queueName, c.msg, c.bodyStart))
            branch.otherwise.foreach(target => step(target, noMatchingHead(branch)))
          case IRSkip(_, _, _, next) => step(next)
          case _: IRParallelEnd => () // The join below waits for every branch to reach its end
          case _: IREnd => option(instr.id, None, at, s"${actor}_finished = true; goto L_END_ACTOR_$actor;")
          case _: IRParallelExec => throw new IllegalArgumentException("nested parallel blocks are forbidden")
        }
      }
    }

    val ends = branches.map { (pc, _, nodes) => (pc, nodes.collect { case e: IRParallelEnd => e.id }) }
    val join = s"${resetScope(block.breakExit)}${finishOnEntry(block.breakExit)}goto L_${block.breakExit};"
    ends match {
      case Nil => option(block.id, Some(block.breakExit), "true", join)
      case (firstPc, firstEnds) :: rest if firstEnds.nonEmpty && rest.forall(_._2.nonEmpty) =>
        val otherEnds = rest.map { (pc, ids) => ids.map(id => s"$pc == $id").mkString("(", " || ", ")") }
        firstEnds.foreach { end =>
          val guard = (s"$firstPc == $end" :: otherEnds).mkString(" && ")
          option(end, Some(block.breakExit), guard, join)
        }
      case _ => sb.append(indent + ":: false\n") // A branch with no reachable barrier disables the join
    }
    sb.append("od;\n")
  }

  override def logicIsSupported(logic: String): Boolean =
    logic match
      case "ltl" => true
      case "ctl" => false
  override def formatLTL(name: String, formula: String): String =
    val spinFormula = rewriteLTL(formula) { (actor, label) =>
      if (label == "ACTOR_END") {
        s"(${actor}_finished == true)"
      } else {
        val branch = for
          id <- userLabels.get(actor).flatMap(_.get(label))
          (fork, arm) <- branchPositions.get((actor, id))
        yield s"($actor@${dispatcher(fork)} && ${branchPc(actor, fork, arm)} == $id)"
        branch.getOrElse(s"$actor@${labelName(label)}")
      }
    }
    s"ltl $name { $spinFormula }"
  override def formatCTL(name: String, formula: String): String =
    println("Error: CTL is not supported for PlusCal target")
    System.exit(1)
    ""

  override def generateTemplateSpecs: String = {
    val sb = new StringBuilder()
    sb.append(getFinishingProperty+"\n")
    sb.append(getMsgDeliveredProperty+"\n")
    sb.append(getValidityProperty+"\n")
    sb.toString()
  }
}
