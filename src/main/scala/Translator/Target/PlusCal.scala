package Translator.Target

import Translator.Frontend.UserSpec
import Translator.IR.*

import scala.collection.mutable
import java.nio.file.Paths
import java.io.{FileWriter, PrintWriter, BufferedWriter}

class PlusCal extends TargetTranslator {
  private val indent = "    "
  private val and = "/\\"

  private var finishedProperties: List[String] = List.empty[String]
  override def getFinishingProperty: String =
    if (!isPropEnabled("FinishingProperty") || finishedProperties.isEmpty) ""
    else s"FinishingProperty == <>(${finishedProperties.mkString(s"\n$and ")})"
  private var deliveryObservers: List[String] = Nil
  private def observerKey(queue: String, msg: String): String =
    s"${getChannelName(queue)}_${getMsgName(msg)}"

  override def getMsgDeliveredProperty: String =
    if !isPropEnabled("MsgDeliveredProperty") then ""
    else
      val clauses = deliveryObservers.map(key => s"(send_$key ~> recv_$key)")
      "MsgDeliveredProperty == " + (if clauses.isEmpty then "TRUE" else clauses.mkString(s"\n$and "))

  private def recordDelivery(direction: String, queue: String, msg: String): String =
    if deliveryObservers.isEmpty then "" else s"${direction}_${observerKey(queue, msg)} := TRUE; "

  override def getValidityProperty: String =
    if (!isPropEnabled("ValidityProperty") || finishedProperties.isEmpty) ""
    else
      val sb = new StringBuilder()
      sb.append(s"ValidityProperty == []((${finishedProperties.mkString(s"\n$and ")}) => (")
      channels.foreach { chan =>
        sb.append(s"Len(channels[\"$chan\"]) = 0 $and ")
      }
      sb.setLength(sb.length - 4)
      sb.append("))")
      sb.toString()

  override def generateUserSpecs(specs: List[UserSpec], targetName: String): String = {
    val sb = new StringBuilder()
    specs.foreach { spec =>
      if logicIsSupported(spec.logic) then
        sb.append(formatLTL(spec.name, spec.formula))
        sb.append("\n")
      else
        println(s"[WARNING] Target '$targetName' does not support ${spec.logic} logic used by '${spec.name}' property. Skipping.")
    }
    sb.append("=============================================================================\n")

    // We also need to add them to .cfg file
    val path = Paths.get(getOutputFile)
    val fileWithExt = path.toString
    val fileWithoutExt = fileWithExt.takeWhile(_ != '.')
    val fileName = fileWithoutExt + ".cfg"
    val writer = new BufferedWriter(new FileWriter(fileName, true))
    try {
      val templates = List("MsgDeliveredProperty", "ValidityProperty", "FinishingProperty").filter(isPropEnabled)
      (userSpecs ++ templates).foreach { name => writer.write(s"$indent$name\n") }
    } finally {
      writer.close()
    }

    sb.toString()
  }

  private var channels: List[String] = List.empty[String]
  private def dispatchLabel(actor: String, id: Int): String = s"TVLx_dispatch_${idInActor(actor, id)}"
  private def branchVariable(actor: String, id: Int, branch: Int): String =
    s"sched_block${idInActor(actor, id)}_branch$branch"
  override def translate(actors: mutable.Map[String, mutable.Map[Int, IRInstruction]]): String = {
    val sb = new StringBuilder()
    indexInstructions(actors)

    val path = Paths.get(getOutputFile)
    val fileNameWithExt = path.getFileName.toString
    val outputFileName = fileNameWithExt.takeWhile(_ != '.')
    sb.append(s"----------------------------- MODULE $outputFileName -----------------------------\n")
    sb.append("EXTENDS Naturals, Sequences, TLC\n\n")
    sb.append("(* --algorithm test\n")

    sb.append("variables\n")
    val channelMessages = collectChannelMessages(actors.values.flatMap(_.values))
    channels = channelMessages.map((q, _) => getChannelName(q)).distinct
    deliveryObservers =
      if isPropEnabled("MsgDeliveredProperty") then channelMessages.map(observerKey)
      else Nil
    val qInit = if channels.isEmpty then "<<>>" else channels.map(q => s"$q |-> <<>>").mkString("[ ", ", ", " ]")
    sb.append(s"${indent}channels = $qInit")
    deliveryObservers.foreach { key =>
      sb.append(s",\n${indent}send_$key = FALSE, recv_$key = FALSE")
    }
    sb.append(";\n\n")

    actors.keys.toSeq.sorted.foreach { actorName =>
      sb.append(translateActor(actorName, actors(actorName)))
    }

    sb.append("end algorithm; *)\n")

    // We also need to generate .cfg file for TLA+
    val cfgFileContents = generateCfgFile()
    val fileWithExt = path.toString
    val fileWithoutExt = fileWithExt.takeWhile(_ != '.')
    val writer = new PrintWriter(fileWithoutExt + ".cfg")
    writer.write(cfgFileContents)
    writer.close()

    sb.toString()
  }

  // Process-level fairness: `fair process` (weak, the default), `fair+ process` (strong) or a plain `process` (no fairness)
  private def processDecl(name: String): String =
    fairness match
      case "strong" => s"fair+ process $name = \"$name\""
      case "none"   => s"process $name = \"$name\""
      case _        => s"fair process $name = \"$name\""

  private def translateActor(name: String, instructions: mutable.Map[Int, IRInstruction]): String = {
    val sb = new StringBuilder()
    val resets = resetsByExit(instructions.values)
    def resetScope(exit: Int): String =
      resets.getOrElse(exit, Nil).map { (variable, initial) => s"$variable := $initial; " }.mkString
    sb.append(processDecl(name) + "\n")
    sb.append("variables\n")
    // Declare finishing variable for current actor
    sb.append(indent + s"${name}_finished = FALSE,\n")
    // Declare loop guards
    val guardVars = collectGuardVars(instructions.values)
    guardVars.foreach { (v, n) =>
      sb.append(indent + s"$v = $n,\n")
    }
    val schedulerVars = collectSchedVars(instructions.values)
    schedulerVars.foreach { (scheduler, starts) =>
      starts.zipWithIndex.foreach { (start, index) =>
        sb.append(indent + s"${branchVariable(name, scheduler, index + 1)} = $start,\n")
      }
    }
    if (sb.endsWith(",\n"))
      sb.setLength(sb.length - 2)
    if (guardVars.nonEmpty || schedulerVars.nonEmpty)
      sb.append("\n")
    sb.append(";\nbegin\n")

    def line(depth: Int, code: String): Unit =
      sb.append(indent * depth + code + "\n")

    def queue(name: String): String = s"""channels["${getChannelName(name)}"]"""

    def receive(queueName: String, msg: String, depth: Int): Unit = {
      val q = queue(queueName)
      line(depth, s"""await Len($q) > 0 $and Head($q) = "${getMsgName(msg)}";""")
      line(depth, s"${recordDelivery("recv", queueName, msg)}$q := Tail($q);")
    }

    def alternatives[A](options: List[A], depth: Int)(emit: (A, Int) => Unit): Unit = options match {
      case Nil => line(depth, "await FALSE;")
      case only :: Nil => emit(only, depth)
      case _ =>
        line(depth, "either")
        options.zipWithIndex.foreach { (option, i) =>
          if i > 0 then line(depth, "or")
          emit(option, depth + 1)
        }
        line(depth, "end either;")
    }

    val ordered = instructions.values.toList.sortBy(_.id)
    val sequential = ordered.filterNot(isParallel)
    def instruction(i: IRInstruction, depth: Int, arm: Option[(IRParallelExec, Int)] = None): Unit = {
      def advance(target: Int): String = arm match {
        case Some((block, branch)) =>
          val label = if target == block.breakExit then instructionLabel(name, target) else dispatchLabel(name, block.id)
          s"${branchVariable(name, block.id, branch)} := $target; goto $label;"
        case None => s"goto ${instructionLabel(name, target)};"
      }

      i match {
        case p: IRQueuePush =>
          val q = queue(p.queueName)
          line(depth, s"""await Len($q) < $channelSizeLimit; $q := Append($q, "${getMsgName(p.msg)}");""")
          line(depth, recordDelivery("send", p.queueName, p.msg) + advance(p.next))

        case p: IRQueuePop =>
          receive(p.queueName, p.msg, depth)
          line(depth, advance(p.next))

        case j: IRJump =>
          line(depth, resetScope(j.target) + advance(j.target))

        case g: IRJumpGuard =>
          line(depth, s"if ${g.guardVarName} > 0 then")
          line(depth + 1, s"${g.guardVarName} := ${g.guardVarName} - 1;")
          line(depth + 1, advance(g.target))
          line(depth, "else")
          line(depth + 1, resetScope(g.next) + advance(g.next))
          line(depth, "end if;")

        case c: IRChoice =>
          alternatives(c.branches, depth) { (target, d) => line(d, advance(target)) }

        case b: IRBranch =>
          val options = b.cases.map(Left(_)) ++ b.otherwise.toList.map(Right(_))
          alternatives(options, depth) { (option, d) =>
            option match {
              case Left(c) =>
                receive(c.queueName, c.msg, d)
                line(d, advance(c.bodyStart))
              case Right(target) =>
                val noMatch = b.cases.map { c =>
                  val q = queue(c.queueName)
                  s"""(IF Len($q) = 0 THEN TRUE ELSE Head($q) /= "${getMsgName(c.msg)}")"""
                }
                if noMatch.nonEmpty then line(d, s"await ${noMatch.mkString(s" $and ")};")
                line(d, advance(target))
            }
          }

        case s: IRSkip =>
          line(depth, s"skip; ${advance(s.next)}")

        case p: IRParallelExec =>
          val branches = p.branches.zipWithIndex.map { (start, index) =>
            val branch = index + 1
            line(depth, s"${branchVariable(name, p.id, branch)} := $start;")
            branchInstructions(instructions, start, p.breakExit).map(branch -> _)
          }
          line(depth, s"goto ${dispatchLabel(name, p.id)};")
          line(0, s"${dispatchLabel(name, p.id)}:")
          val steps = branches.flatten.filterNot(_._2.isInstanceOf[IRParallelEnd])
          // All awaits and writes in an arm share the dispatcher label and form one PlusCal step
          alternatives(steps.map(Some(_)) :+ None, depth) { (option, d) =>
            option match {
              case Some((branch, step)) =>
                line(d, s"await ${branchVariable(name, p.id, branch)} = ${step.id};")
                instruction(step, d, Some((p, branch)))
              case None =>
                val finished = branches.zipWithIndex.map { (nodes, index) =>
                  val position = branchVariable(name, p.id, index + 1)
                  nodes.collect { case (_, end: IRParallelEnd) => end.id } match {
                    case Nil => "FALSE"
                    case end :: Nil => s"$position = $end"
                    case ids => s"$position \\in ${ids.mkString("{", ", ", "}")}"
                  }
                }
                if finished.nonEmpty then line(d, s"await ${finished.mkString(s" $and ")};")
                line(d, resetScope(p.breakExit) + s"goto ${instructionLabel(name, p.breakExit)};")
            }
          }

        case _: IRParallelEnd => () // Branches at an end wait for the join
        case _: IREnd => line(depth, s"goto L_END_ACTOR_$name;")
      }
    }

    sequential.foreach { i =>
      line(0, s"${instructionLabel(name, i.id)}:")
      instruction(i, 1)
    }

    sb.append(s"L_END_ACTOR_$name:\n")
    sb.append(indent + s"${name}_finished := TRUE;\n")
    finishedProperties = finishedProperties :+ s"(${name}_finished = TRUE)"
    sb.append("end process;\n\n")
    sb.toString()
  }

  override def logicIsSupported(logic: String): Boolean =
    logic match
      case "ltl" => true
      case "ctl" => false
  private var userSpecs: List[String] = List()
  override def formatLTL(name: String, formula: String): String =
    // For PlusCal target we also need to store formula's name to generate .cfg file
    userSpecs = name :: userSpecs

    val unsupportedPattern = "\\b([UW])\\b".r
    unsupportedPattern.findFirstIn(formula) match {
      case Some(op) =>
        println(s"[WARNING] Unsupported LTL operator '$op' found in property '$name'. TLA+ does not natively support Until (U) or Weak Until (W). Property might fail to compile.")
      case None =>
    }

    // Normalize 'G' and 'F', if any
    val normalizedFormula = formula
      .replaceAll("\\bG\\b", "[]")
      .replaceAll("\\bF\\b", "<>")

    // Patterns <actor name>.<label>
    val pattern = "([a-zA-Z_0-9]+)\\.([a-zA-Z_0-9]+)".r

    // Inside parallel the actor stays at the dispatcher, and the branch PC identifies its position
    val tlaFormula = pattern.replaceAllIn(normalizedFormula, m => {
      val actor = m.group(1)
      val label = m.group(2)
      if (label == "ACTOR_END") {
        s"""(${actor}_finished = TRUE)"""
      } else {
        userLabels.get(actor).flatMap(_.get(label)) match {
          case Some(id) =>
            branchPositions.get((actor, id)) match {
              case Some((block, branch)) =>
                s"""(pc["$actor"] = "${dispatchLabel(actor, block)}" && ${branchVariable(actor, block, branch)} = $id)"""
              case None => s"""(pc["$actor"] = "${instructionLabel(actor, id)}")"""
            }
          case None =>
            println(s"[WARNING] Label $actor.$label not found! Property might fail to compile.")
            s"""(pc["$actor"] = "$label")"""
        }
      }
    })
    val formatted = tlaFormula
      .replace("->", "=>")
      .replace("&&", "/\\")
      .replace("||", "\\/")
      .replace("!", "~")

    s"$name == $formatted"
  override def formatCTL(name: String, formula: String): String =
    println("Error: CTL is not supported for PlusCal target")
    System.exit(1)
    ""

  private def generateCfgFile(): String = {
    val sb = new StringBuilder()
    sb.append("SPECIFICATION Spec\n\n")

    if !isPropEnabled("AllTemplateProperties") || finishedProperties.isEmpty then
      sb.append("CHECK_DEADLOCK FALSE\n")

    sb.append("PROPERTIES\n")

    sb.toString()
  }

  override def generateTemplateSpecs: String = {
    val sb = new StringBuilder()
    sb.append(getFinishingProperty+"\n")
    sb.append(getMsgDeliveredProperty+"\n")
    sb.append(getValidityProperty+"\n")
    sb.toString()
  }
}
