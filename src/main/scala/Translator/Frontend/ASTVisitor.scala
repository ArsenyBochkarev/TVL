package Translator.Frontend

import Grammar.TVLParser.*
import Translator.IR.*
import Translator.IR.Lib.QueueCondition
import Translator.Frontend.UserSpec

import scala.collection.mutable
import scala.jdk.CollectionConverters.*

class ASTVisitor(val debug: Boolean = false) {
  // actor name -> (label name -> instruction id)
  private val labels = mutable.Map[/*actor name=*/String, mutable.Map[/*label name*/String, /*instruction id*/Int]]()
  // actor name -> (msg name -> instruction id)
  private val receiveMap = mutable.Map[/*actor name=*/String, mutable.Map[/*label name*/String, /*instruction id*/Int]]()
  def getLabels: Map[String, Map[String, Int]] = labels.map(kv => kv._1 -> kv._2.toMap).toMap
  private val userSpecs = mutable.ListBuffer[UserSpec]()
  // Sorted like the .tvir dump: spec order is not meaningful, and the canonical order
  // makes a .tvl run and its .tvir round-trip produce identical target output
  def getUserSpecs: List[UserSpec] = userSpecs.toList.sortBy(s => (s.name, s.formula))
  private val templateSpecs = mutable.ListBuffer[String]()
  def getTemplateSpecs: List[String] = templateSpecs.toList

  private var pcCounter = 0
  private var scheduler: (Int, Int) = (-1, -1) // We'll need it for `parallel` blocks
  private def nextId(): Int = { pcCounter += 1; pcCounter }
  private val actorProcedures = mutable.Map[String, mutable.Map[Int, IRInstruction]]()
  def getIR: mutable.Map[String, mutable.Map[Int, IRInstruction]] = actorProcedures
  private val branchExits = mutable.ArrayBuffer.empty[IRJump]
  // Instruction IDs after current break/parallel block
  private val breakStack = mutable.Stack[Int]()

  private def getQueueName(receiver: String, sender: String): String = s"Q[$receiver][$sender]"
  private def getGuardVarName(id: Int, actorName: String): String = s"guard_${actorName}_$id"

  def visitProgram(ctx: ProgramContext): Unit = {
    // Actors
    ctx.module_def().actor_def().asScala.foreach { actorCtx =>
      val name = actorCtx.actor_name().getText
      actorProcedures(name) = mutable.Map[Int, IRInstruction]()

      val startId = nextId()
      val endId = translateBlock(actorCtx.block(), name, startId)
      actorProcedures(name)(endId) = IREnd(endId, actorCtx.getStop.getLine, scheduler)
      connectTerminalBranches(actorProcedures(name), endId)
    }

    ctx.module_def().spec_def().asScala.foreach { specCtx =>
      // User specs
      specCtx.formula_def().asScala.foreach { fCtx =>
        val logic = fCtx.logic_type().getText.toLowerCase
        val name = Mangling.literal(fCtx.formula_name().getText)
        val rawFormulaStr = fCtx.STRING().getText
        val formula = rawFormulaStr.substring(1, rawFormulaStr.length - 1)
        userSpecs.append(UserSpec(logic, name, formula))
      }
      // Template specs
      specCtx.template_property_def().asScala.foreach { tpCtx =>
          val propName = tpCtx.getStart.getText
          templateSpecs.append(propName)
      }
    }

    // There can also be some reserved names for labels
    // Some of them will be transformed into user-defined ones
    // E.g. expired_msg_Ping[2] matches to Ping_loss_detected by the message name Ping
    // So that the generated formula still refers to the concrete label for branch index 2
    def baseLabel(label: String): String = Mangling.display(label).takeWhile(_ != '[')
    var lossDetectionPropertySet = false
    val lossDetectionPropertyEnabled = templateSpecs.contains("LossDetectionProperty")
    labels.toList.sortBy(_._1).foreach { (actor, actorLabels) =>
      val labelNames = actorLabels.keys.toList.sorted

      // Recovery property: [] (fail_i -> <> start_i)
      val recoveryPropertyEnabled = templateSpecs.contains("RecoveryProperty")
      val failLabels = labelNames.filter(l => baseLabel(l).toLowerCase.startsWith("fail_"))
      val startLabels = labelNames.filter(l => baseLabel(l).toLowerCase.startsWith("start_"))

      if (failLabels.nonEmpty && startLabels.nonEmpty && recoveryPropertyEnabled) {
        var recovNum = 0
        failLabels.foreach { fail =>
          startLabels.foreach { start =>
            val formula = s"[] ($actor.$fail -> <> $actor.$start)"
            userSpecs.append(UserSpec("ltl", s"RecoveryProperty_${actor}_${fail}_$recovNum", formula))
            recovNum += 1
          }
        }
      } else if (recoveryPropertyEnabled) {
        println(s"[WARNING] Recovery property enabled but no reserved `fail_*` and `start_*` labels found. Skipping.")
      } else if (failLabels.nonEmpty && startLabels.nonEmpty) {
        println(s"[WARNING] Recovery property disabled but reserved `fail_*` and `start_*` labels found.")
      }

      // Loss Detection: [] (expired_msg => <> msg_loss_detected)
      // These labels should be in different actors
      val expiredLabels = labelNames.filter(l => baseLabel(l).startsWith("expired_msg_"))
      var lossDetectNum = 0
      expiredLabels.foreach { expLabel =>
        val msgName = baseLabel(expLabel).stripPrefix("expired_msg_")
        labels.toList.sortBy(_._1).foreach { (otherActor, otherActorLabels) =>
          if (otherActor != actor)
            val otherActorLabelNames = otherActorLabels.keys.toList.sorted
            otherActorLabelNames.filter(l => baseLabel(l) == s"${msgName}_loss_detected").foreach { ldLabel =>
              if (lossDetectionPropertyEnabled)
                val formula = s"[] ($actor.$expLabel -> <>($otherActor.$ldLabel))"
                userSpecs.append(UserSpec("ltl", s"LossDetection_${actor}_${expLabel}_$lossDetectNum", formula))
                lossDetectNum += 1
                lossDetectionPropertySet = true
              else
                println(s"[WARNING] Loss detection property disabled but reserved `expired_msg_*` and `*_loss_detected` labels found.")
            }
        }
      }
    }
    if !lossDetectionPropertySet && lossDetectionPropertyEnabled then
      println(s"[WARNING] Loss detection property enabled but no reserved `expired_msg_*` and `*_loss_detected` labels found. Skipping.")

    if (debug) dumpIR()
  }

  private def translateBlock(ctx: BlockContext, actor: String, startId: Int): Int = {
    var currentPc = startId
    ctx.block_item().asScala.foreach { item =>
      item.label_def().asScala.foreach { label =>
        labels.getOrElseUpdate(actor, mutable.Map.empty).update(label.name().getText, currentPc)
      }
      currentPc = translateStatement(item.statement(), actor, currentPc)
    }
    currentPc
  }

  private def addBranchExit(actor: String, from: Int, line: Int, to: Int): Unit = {
    val jump = IRJump(from, line, scheduler, to)
    actorProcedures(actor)(from) = jump
    branchExits += jump
  }

  private def connectTerminalBranches(instructions: mutable.Map[Int, IRInstruction], end: Int): Unit = {
    // Nested branches emit their exits before the enclosing branch emits its own exit
    val terminalExits = mutable.Set.empty[Int]
    for (jump <- branchExits.reverseIterator if jump.target == end || terminalExits(jump.target)) terminalExits += jump.id
    branchExits.clear()
    if terminalExits.nonEmpty then
      instructions --= terminalExits
      def destination(id: Int): Int = if terminalExits(id) then end else id
      instructions.mapValuesInPlace { (_, instruction) =>
        instruction match {
          case i: IRQueuePush => i.copy(next = destination(i.next))
          case i: IRQueuePop => i.copy(next = destination(i.next))
          case i: IRSkip => i.copy(next = destination(i.next))
          case i: IRJump => i.copy(target = destination(i.target))
          case i: IRJumpGuard => i.copy(next = destination(i.next), target = destination(i.target))
          case i: IRChoice => i.copy(branches = i.branches.map(destination))
          case i: IRBranch => i.copy(cases = i.cases.map(c => c.copy(bodyStart = destination(c.bodyStart))),
            otherwise = i.otherwise.map(destination))
          case i: IRParallelExec => i.copy(branches = i.branches.map(destination), breakExit = destination(i.breakExit))
          case i: IRParallelEnd => i.copy(joinPc = destination(i.joinPc))
          case i: IREnd => i
        }
      }
  }

  private def translateStatement(ctx: StatementContext, actor: String, currentPc: Int): Int = {
    val nextPc = nextId()

    // SEND
    if (ctx.send_stmt() != null) {
      val s = ctx.send_stmt()
      val qName = getQueueName(s.actor_name().getText, actor)
      actorProcedures(actor)(currentPc) = IRQueuePush(currentPc, s.getStart.getLine, scheduler, nextPc, qName, s.msg_name().getText)
      nextPc
    }

    // RECEIVE
    else if (ctx.receive_stmt() != null) {
      val r = ctx.receive_stmt()
      val qName = getQueueName(actor, r.actor_name().getText)
      val msgName = r.msg_name().getText
      receiveMap.getOrElseUpdate(actor, mutable.Map.empty[String, Int]).update(msgName, currentPc)
      actorProcedures(actor)(currentPc) = IRQueuePop(currentPc, r.getStart.getLine, scheduler, nextPc, qName, msgName)
      nextPc
    }

    // RECEIVE ALTS
    else if (ctx.receive_alts_stmt() != null) {
      val rAlts = ctx.receive_alts_stmt()
      val exitPc = nextId()

      val cases = rAlts.receive_case().asScala.map { c =>
        val header = c.receive_header(0)
        val qName = getQueueName(actor, header.actor_name().getText)
        val bodyStart = nextId()
        val bodyEnd = translateBlock(c.block(), actor, bodyStart)
        addBranchExit(actor, bodyEnd, rAlts.getStart.getLine, exitPc)
        val msgName = header.msg_name().getText
        receiveMap.getOrElseUpdate(actor, mutable.Map.empty[String, Int]).update(msgName, bodyStart)
        QueueCondition(qName, msgName, bodyStart)
      }.toList

      val otherwiseStart = if (rAlts.otherwise_case() != null) {
        val otherwiseCase = rAlts.otherwise_case()
        val otherwiseBodyStart = nextId()
        val otherwiseBodyEnd = translateBlock(otherwiseCase.block(), actor, otherwiseBodyStart)
        addBranchExit(actor, otherwiseBodyEnd, otherwiseCase.getStart.getLine, exitPc)
        Some(otherwiseBodyStart)
      } else {
        None
      }

      val branchInstr = IRBranch(currentPc, rAlts.getStart.getLine, scheduler, cases, otherwiseStart)
      actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(currentPc, branchInstr)
      exitPc
    }

    // CHOOSE
    else if (ctx.choose_stmt() != null) {
      val chooseStmt = ctx.choose_stmt()
      val branches = chooseStmt.choose_case().asScala.map(_.block())
      val branchStarts = branches.map(_ => nextId()).toList
      val afterChoice = nextId()

      val choiceInstr = IRChoice(currentPc, chooseStmt.getStart.getLine, scheduler, branchStarts)
      actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(currentPc, choiceInstr)

      branches.zip(branchStarts).foreach { (branch, start) =>
        val end = translateBlock(branch, actor, start)
        addBranchExit(actor, end, chooseStmt.getStart.getLine, afterChoice)
      }
      afterChoice
    }

    // REPEAT
    else if (ctx.repeat_stmt() != null) {
      val r = ctx.repeat_stmt()
      val loopStart = currentPc
      val afterLoop = nextId()

      breakStack.push(afterLoop)

      if (r.index_expr() != null) {
        // Countable loop
        val guardCheckPc = loopStart
        val bodyStart = nextId()
        val bodyEnd = translateBlock(r.block(), actor, bodyStart)

        val loopBackInstr = IRJump(bodyEnd, r.getStart.getLine, scheduler, guardCheckPc)
        actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(bodyEnd, loopBackInstr)

        val guardVar = getGuardVarName(guardCheckPc, actor)
        val iterations = r.index_expr().getText.toInt
        val jumpGuardInstr = IRJumpGuard(guardCheckPc, r.getStart.getLine, scheduler, afterLoop, guardVar, bodyStart, iterations)
        actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(guardCheckPc, jumpGuardInstr)
      } else {
        // Uncountable loop
        val bodyEnd = translateBlock(r.block(), actor, loopStart)
        val jumpInstr = IRJump(bodyEnd, r.getStart.getLine, scheduler, loopStart)
        actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(bodyEnd, jumpInstr)
      }

      breakStack.pop()
      afterLoop
    }

    // BREAK
    else if (ctx.break_stmt() != null) {
      if breakStack.isEmpty then
        FrontendException.fail(ctx.getStart,
          s"break requires an enclosing repeat or parallel (in actor ${Mangling.display(actor)})")
      actorProcedures(actor)(currentPc) = IRJump(currentPc, ctx.getStart.getLine, scheduler, breakStack.top)
      nextId()
    }

    // SKIP
    else if (ctx.skip_stmt() != null) {
      val skipInstr = IRSkip(currentPc, ctx.skip_stmt().getStart.getLine, scheduler, nextPc)
      actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(currentPc, skipInstr)
      nextPc
    }

    // PARALLEL
    else if (ctx.parallel_stmt() != null) {
      if scheduler._1 != -1 then
        FrontendException.fail(ctx.getStart, s"nested parallel blocks are forbidden (in actor ${Mangling.display(actor)})")
      val branches = ctx.parallel_stmt().block().asScala
      val branchStarts = branches.map(_ => nextId()).toList
      val joinPc = nextId()

      scheduler = (-1, 0)
      val parallelExecInstr = IRParallelExec(currentPc, ctx.parallel_stmt().getStart.getLine, scheduler, branchStarts, joinPc)
      actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(currentPc, parallelExecInstr)

      var branchNum: Int = 1
      breakStack.push(joinPc)
      branches.zip(branchStarts).foreach { (b, start) =>
        scheduler = (currentPc, branchNum)
        val end = translateBlock(b, actor, start)
        val parallelEndInstr = IRParallelEnd(end, ctx.parallel_stmt().getStart.getLine, scheduler, joinPc) // Wait here for all parallel branches to end
        actorProcedures.getOrElseUpdate(actor, mutable.Map.empty[Int, IRInstruction]).update(end, parallelEndInstr)
        branchNum += 1
      }
      breakStack.pop()
      scheduler = (-1, -1)
      joinPc
    }

    else currentPc
  }

  private def dumpIR(): Unit = {
    actorProcedures.keys.toSeq.sorted.foreach { actor =>
      println(s"\n=== Flow for actor: $actor ===")
      val instrs = actorProcedures(actor)
      // startId for current actor is its min ID
      val startId = instrs.keys.min

      val visited = mutable.Set[Int]()
      val queue = mutable.Queue[Int](startId)

      // BFS:
      while (queue.nonEmpty) {
        val id = queue.dequeue()
        if (!visited.contains(id) && instrs.contains(id)) {
          visited.add(id)
          val instr = instrs(id)
          printInstruction(instr)

          instr.successors.foreach { succ =>
            if (!visited.contains(succ)) queue.enqueue(succ)
          }
        }
      }
    }
  }

  private def printInstruction(i: IRInstruction): Unit = {
    val successorsStr = if (i.successors.nonEmpty) s", NEXT: [${i.successors.mkString(", ")}]" else "ACTOR END"
    println(f"  [${i.id}%03d] ${formatInstr(i)}$successorsStr")
  }

  // TODO: make this instruction-specific
  private def formatInstr(i: IRInstruction): String = i match
    case b: IRBranch =>
      val casesStr = b.cases.map(c => s"JUMP TO [${c.bodyStart}] IF (${c.msg} from ${c.queueName})").mkString(", ")
      val otherStr = b.otherwise.map(o => s", otherwise -> [$o]").getOrElse("")
      s"BRANCH: { $casesStr$otherStr }"
    case IRParallelExec(_, _, _, branches, breakExit) => s"PARALLEL START: branches -> [${branches.mkString(", ")}], break -> [$breakExit]"
    case IRParallelEnd(_, _, _, j) => s"PARALLEL_END"
    case IRQueuePush(_, _, _, next, q, m) => s"PUSH $m to $q"
    case IRQueuePop(_, _, _, next, q, m) => s"POP $m from $q"
    case IRChoice(_, _, _, _) => "CHOICE"
    case IRJump(_, _, _, _) => s"JUMP"
    case IRJumpGuard(_, _, _, n, v, t, _) => s"JUMP TO [$t] IF $v > 0, ELSE to [$n]"
    case IREnd(_, _, _) => ""
    case IRSkip(_, _, _, _) => "SKIP"
    case _ =>
      val succ = if (i.successors.nonEmpty) s" -> [${i.successors.mkString(", ")}]" else ""
      s"${i.getClass.getSimpleName.replace("IR", "")}$succ"
}
