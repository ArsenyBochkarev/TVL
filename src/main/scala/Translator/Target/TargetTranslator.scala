package Translator.Target

import Translator.Frontend.{Mangling, UserSpec}
import Translator.IR.{IRBranch, IRInstruction, IRJumpGuard, IRParallelExec, IRQueuePop, IRQueuePush}
import Translator.Mapping.SourceMapper

import scala.collection.mutable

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

  private val queueEndpoints = """Q\[([a-zA-Z_0-9]+)\]\[([a-zA-Z_0-9]+)\]""".r
  def getChannelName(n: String): String = n match
    case queueEndpoints(receiver, sender) => Mangling.channel(receiver, sender)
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
  // Guard vars for loops
  def collectGuardVars(instrs: Iterable[IRInstruction]): Set[(String, Int)] = {
    instrs.collect {
      case IRJumpGuard(_, _, _, _, v, _, i) => (v, i)
    }.toSet
  }
  // Scheduler vars for parallel blocks
  def collectSchedVars(instrs: Iterable[IRInstruction]): List[(Int, Int)] = {
    instrs.collect {
      case IRParallelExec(schedulerPc, _, _, b, _) => (schedulerPc, b.size)
    }.toList
  }
  def isParallel(inst: IRInstruction): Boolean = inst.scheduler._1 != -1
  def getMsgDeliveredProperty: String // Part of validity property
  def getFinishingProperty: String // Both finishing property and progress (no deadlocks)
  def getValidityProperty: String // If protocol ends, all queues should be empty
  def translate(actors: mutable.Map[String, mutable.Map[Int, IRInstruction]]): String
