package Translator.Target

import Translator.Frontend.{Mangling, UserSpec}
import Translator.IR.{IRBranch, IRInstruction, IRJumpGuard, IRParallelEnd, IRParallelExec, IRQueuePop, IRQueuePush}
import Translator.Mapping.SourceMapper

import scala.collection.mutable
import scala.util.matching.Regex

def targetIsValid(target: String): Boolean =
  target match {
    case "tla" => true
    case "spin" => true
    case "curtis" => true
    case _ => false
  }

trait TargetTranslator:
  private var outputFileName: String = ""
  def setOutputFile(s: String): Unit = outputFileName = s
  def getOutputFile: String = outputFileName
  var channelSizeLimit: Int = 20
  def setChannelSizeLimit(newLimit: Int): Unit = channelSizeLimit = newLimit

  // Fairness assumed for verification: "weak" (default) | "strong" | "none"
  var fairness: String = "weak"
  def setFairness(f: String): Unit = fairness = f

  private val sourceMapper: SourceMapper = SourceMapper()
  def getMapper: SourceMapper = sourceMapper

  private val allProperties: Set[String] = Set("AllTemplateProperties", "FinishingProperty", "MsgDeliveredProperty", "ValidityProperty", "RecoveryProperty", "LossDetectionProperty")
  private var enabledProperties: Set[String] = Set("AllTemplateProperties")
  def setEnabledProperties(props: List[String]): Unit = {
    enabledProperties = props.toSet
    for (x <- enabledProperties)
      if (!allProperties.contains(x))
        println(s"Error: erroneous name for generating template property. Possible values: " + allProperties.toString())
        System.exit(1)
  }
  def isPropEnabled(prop: String): Boolean = {
    enabledProperties.contains("AllTemplateProperties") || enabledProperties.contains(prop)
  }

  var userLabels: Map[String, Map[String, Int]] = Map.empty
  def setUserLabels(l: Map[String, Map[String, Int]]): Unit = {
    userLabels = l
  }

  def generateTemplateSpecs: String = {
    val sb = new StringBuilder()
    sb.append(getFinishingProperty)
    sb.append(getMsgDeliveredProperty)
    sb.append(getValidityProperty)
    sb.toString()
  }
  def logicIsSupported(logic: String): Boolean
  // This includes both fully user-defined specs and enabled label-based template specs
  def generateUserSpecs(specs: List[UserSpec], targetName: String): String = {
    val sb = new StringBuilder()
    specs.foreach { spec =>
      if logicIsSupported(spec.logic) then
        sb.append(formatLogic(spec.logic, spec.name, spec.formula))
        sb.append("\n")
      else
        println(s"[WARNING] Target '$targetName' does not support ${spec.logic} logic used by '${spec.name}' property. Skipping.")
    }
    sb.toString()
  }
  private def formatLogic(logic: String, name: String, formula: String): String =
    logic match
      case "ltl" => formatLTL(name, formula)
      case "ctl" => formatCTL(name, formula)
  def formatLTL(name: String, formula: String): String
  def formatCTL(name: String, formula: String): String

  // The frontend has already encoded indices into identifiers, so match actor.label before single-letter operators
  private lazy val ltlToken = """\b(\w+)\s*\.\s*(\w+)\b|\b[FGUW]\b|->|&&|\|\||!""".r

  protected def rewriteLTL(formula: String, operator: String => String = identity)(reference: (String, String) => String): String =
    ltlToken.replaceAllIn(formula, m => {
      val replacement = m.matched match
        case "G" => "[]"
        case "F" => "<>"
        case _ if m.group(1) != null => reference(m.group(1), m.group(2))
        case op => operator(op)
      Regex.quoteReplacement(replacement)
    })

  def getChannelName(n: String): String = n match
    case Mangling.queueEndpoints(receiver, sender) => Mangling.channel(receiver, sender)
    case _ => n.replace("[", "_").replace("]", "").replaceAll("[^a-zA-Z0-9_]", "_")
  def getMsgName(m: String): String = s"MSG_$m"
  protected def collectChannelMessages(instrs: Iterable[IRInstruction]): List[(String, String)] =
    instrs.iterator.flatMap {
      case p: IRQueuePush => List(p.queueName -> p.msg)
      case p: IRQueuePop => List(p.queueName -> p.msg)
      case b: IRBranch => b.cases.map(c => c.queueName -> c.msg)
      case _ => Nil
    }.toSet.toList.sorted
  def getSchedVarName(parallelBlockNum: Int, branchNum: Int): String =
    s"sched_block${parallelBlockNum}_branch$branchNum"

  protected var branchPositions = Map.empty[(String, Int), (Int, Int)]
  private var sharedIds = Set.empty[Int]
  protected def idInActor(actor: String, id: Int): String =
    if sharedIds.contains(id) then s"${id}__${actor}" else id.toString
  protected def instructionLabel(actor: String, id: Int): String = s"L_${idInActor(actor, id)}"

  protected def indexInstructions(actors: mutable.Map[String, mutable.Map[Int, IRInstruction]]): Unit = {
    // TVL-generated PCs are globally unique, but a TVIR file can number each actor independently
    val nodes = for
      (actor, instructions) <- actors.toList.sortBy(_._1)
      i <- instructions.values.toList.sortBy(_.id)
    yield (actor, i)
    sharedIds = nodes.groupMapReduce(_._2.id)(_ => 1)(_ + _).collect { case (id, count) if count > 1 => id }.toSet
    branchPositions = nodes.collect { case (actor, i) if isParallel(i) => (actor, i.id) -> i.scheduler }.toMap
    for (actor, i) <- nodes do
      getMapper.add(instructionLabel(actor, i.id), i.lineNumber)
  }

  // Guard vars for loops
  def collectGuardVars(instrs: Iterable[IRInstruction]): Set[(String, Int)] = {
    instrs.collect {
      case IRJumpGuard(_, _, _, _, v, _, i) => (v, i)
    }.toSet
  }
  // Each branch starts at its first IR instruction
  def collectSchedVars(instrs: Iterable[IRInstruction]): List[(Int, List[Int])] = {
    instrs.collect {
      case p: IRParallelExec => (p.id, p.branches)
    }.toList.sortBy(_._1)
  }
  /** Reachable instructions in one parallel branch, up to its barrier or a break */
  protected def branchInstructions(instructions: collection.Map[Int, IRInstruction], start: Int, breakExit: Int): List[IRInstruction] = {
    val visited = mutable.LinkedHashSet.empty[Int]
    val pending = mutable.Queue(start)
    while pending.nonEmpty do
      val pc = pending.dequeue()
      if pc != breakExit && visited.add(pc) then
        val instr = instructions(pc)
        if !instr.isInstanceOf[IRParallelEnd] then pending.enqueueAll(instr.successors)
    visited.toList.map(instructions)
  }
  /** Restore loop counters on exit, including those in a cancelled sibling branch */
  protected def resetsByExit(instrs: Iterable[IRInstruction]): Map[Int, List[(String, Int)]] = {
    val loops = instrs.collect { case g: IRJumpGuard => g }.toList
    val loopResets = loops.map(g => g.next -> (g.guardVarName -> g.iterations))
    val branchLoops = loops.groupBy(_.scheduler._1)
    val parallelResets = for
      p <- instrs.collect { case p: IRParallelExec => p }
      loop <- branchLoops.getOrElse(p.id, Nil)
    yield p.breakExit -> (loop.guardVarName -> loop.iterations)
    (loopResets ++ parallelResets).groupMap(_._1)(_._2).view.mapValues(_.distinct.sorted).toMap
  }
  def isParallel(inst: IRInstruction): Boolean = inst.scheduler._1 != -1
  def getMsgDeliveredProperty: String // Part of validity property
  def getFinishingProperty: String // Both finishing property and progress (no deadlocks)
  def getValidityProperty: String // If protocol ends, all queues should be empty
  def translate(actors: mutable.Map[String, mutable.Map[Int, IRInstruction]]): String
