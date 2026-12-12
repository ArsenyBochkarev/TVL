package Target

import Translator.Frontend.{FrontendPipeline, FrontendResult, TVIRReader}
import Translator.IR.{IRBranch, IRJump, IRJumpGuard, IRParallelExec, IRQueuePush}
import Translator.Target.*
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

import java.nio.file.Files
import scala.util.matching.Regex

class TranslationRulesSpec extends AnyFunSuite {

  private def translateDelivery(source: String, target: TargetTranslator): (String, String) = {
    val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    val dir = Files.createTempDirectory("tvl-delivery")
    try {
      target.setOutputFile(dir.resolve("Delivery.tla").toString)
      target.setEnabledProperties(model.templateSpecs)
      val code = target.translate(model.ir)
      if target.isInstanceOf[PlusCal] then
        target.generateUserSpecs(model.userSpecs, "tla")
        val cfg = Files.readString(dir.resolve("Delivery.cfg"))
        assert(cfg.linesIterator.count(_.trim == "MsgDeliveredProperty") == 1)
      (code, target.getMsgDeliveredProperty)
    } finally {
      Files.deleteIfExists(dir.resolve("Delivery.cfg"))
      Files.delete(dir)
    }
  }

  private val gateways = List(
    "receive alts" ->
      """receive alts {
        |    PayReq from Client1 => { skip }
        |    PayReq from Client2 => { skip }
        |}""".stripMargin,
    "two sequential receives" ->
      "receive PayReq from Client1; receive PayReq from Client2",
    "parallel receive and receive alts" ->
      """parallel { receive PayReq from Client1 } and {
        |    receive alts { PayReq from Client2 => { skip } otherwise => { skip } }
        |}""".stripMargin
  )

  gateways.foreach { (form, gateway) =>
    test(s"PlusCal tracks PayReq delivery independently for both senders with $form") {
      val (code, property) = translateDelivery(
        s"""module Delivery
           |actor Client1 { send PayReq to Gateway }
           |actor Client2 { send PayReq to Gateway }
           |actor Gateway { $gateway }
           |specs { MsgDeliveredProperty; }
           |""".stripMargin, new PlusCal())

      assert(property.contains("""\A q \in {"Q_Gateway_Client1", "Q_Gateway_Client2"}"""))
      for (client <- List("Client1", "Client2")) {
        val channel = s"Q_Gateway_$client"
        val queue = s"""channels["$channel"]"""
        assert(code.contains(s"$channel |-> <<>>"))
        assert(code.contains(s"""$queue := Append($queue, "MSG_PayReq")"""))
        assert(code.contains(s"""Head($queue) = "MSG_PayReq""""))
        assert(code.contains(s"$queue := Tail($queue)"))
      }
    }
  }

  test("delivery includes a sent message kind even when only a different kind is received on its channel") {
    val source =
      """module Delivery
        |actor Client { send PayReq to Gateway; send Thanks to Gateway }
        |actor Gateway { receive Thanks from Client }
        |specs { MsgDeliveredProperty; }
        |""".stripMargin
    val (tla, tlaProperty) = translateDelivery(source, new PlusCal())
    val queue = """channels["Q_Gateway_Client"]"""
    assert(tla.contains(s"""Append($queue, "MSG_PayReq")"""))
    assert(tla.contains(s"""Head($queue) = "MSG_Thanks""""))
    assert(tlaProperty.contains("channels[q] = <<>>"))
    assert(tlaProperty.contains("Len(channels'[q]) < Len(channels[q])"))

    val (spin, spinProperty) = translateDelivery(source, new Promela())
    for (msg <- List("PayReq", "Thanks"))
      assert(spin.contains(s"Q_Gateway_Client ! MSG_$msg; TVLx_sent(Q_Gateway_Client)"))
    assert(spin.contains("Q_Gateway_Client ? MSG_Thanks; TVLx_received(Q_Gateway_Client)"))
    assert(spinProperty.contains("[]<> (TVLx_deliveryRemaining <= 0)"))
  }

  test("delivery holds vacuously in a model with no messages") {
    val source = "module Delivery actor Idle { skip } specs { MsgDeliveredProperty; }"
    assert(translateDelivery(source, new PlusCal())._2 == "MsgDeliveredProperty == TRUE")
    val (_, promela) = translateDelivery(source, new Promela())
    assert(promela == "ltl MsgDeliveredProperty { true }")
  }

  test("PlusCal lists each selected template and supported user property once in the TLC configuration") {
    val templates = List("FinishingProperty", "MsgDeliveredProperty", "ValidityProperty")
    val selections = templates.map(name => name -> List(name)) :+ ("AllTemplateProperties" -> templates)
    val dir = Files.createTempDirectory("tvl-cfg-properties")
    val cfg = dir.resolve("Config.cfg")
    try {
      for (selection, expected) <- selections do
        val source = s"""module Config
                        |actor Sender { send Ping to Receiver }
                        |actor Receiver { receive Ping from Sender }
                        |specs {
                        |    $selection;
                        |    ltl EventuallyDone: "F Receiver.ACTOR_END";
                        |    ctl CanFinish: "EF Receiver.ACTOR_END";
                        |}""".stripMargin
        val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
        val target = new PlusCal()
        target.setEnabledProperties(model.templateSpecs)
        target.setOutputFile(dir.resolve("Config.tla").toString)
        target.translate(model.ir)
        target.generateTemplateSpecs
        target.generateUserSpecs(model.userSpecs, "tla")
        val names = Files.readString(cfg).linesIterator.map(_.trim).dropWhile(_ != "PROPERTIES").drop(1)
        assert(names.filter(_.nonEmpty).toList.sorted == ("EventuallyDone" :: expected).sorted, selection)
    } finally {
      Files.deleteIfExists(cfg)
      Files.delete(dir)
    }
  }

  test("Promela preserves labels on the same instruction across a TVIR round-trip") {
    val source = CharStreams.fromString("module Aliases actor A { BB: Aa: skip }")
    val result = FrontendPipeline.run(source, debug = false)
    def promela(model: FrontendResult): String = {
      val target = new Promela()
      target.setUserLabels(model.labels)
      target.translate(model.ir)
    }

    val code = promela(result)
    assert(code.contains(s"Aa:\nBB:\nL_${result.labels("A")("Aa")}:"))
    assert(code == promela(TVIRReader.fromTVIRString(result.toTVIRString)))
  }

  test("fork initializes each branch and break restores the counter of an interrupted sibling loop") {
    val source = """module Cancel actor A {
                   |  outer: repeat 2 {
                   |    parallel { cancel: break } and { again: repeat 3 { skip } }
                   |  }
                   |}""".stripMargin
    val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    val actor = model.ir("A")
    val jump = actor(model.labels("A")("cancel")).asInstanceOf[IRJump]
    val loop = actor(model.labels("A")("again")).asInstanceOf[IRJumpGuard]
    val parallel = actor(jump.scheduler._1).asInstanceOf[IRParallelExec]
    val dir = Files.createTempDirectory("tvl-cancel")
    try {
      for ((target, assign) <- List((new Promela(), "="), (new PlusCal(), ":="))) {
        target.setOutputFile(dir.resolve("Cancel.tla").toString)
        val code = target.translate(model.ir)
        val spin = target.isInstanceOf[Promela]
        def branchPc(i: Int) = target.getSchedVarName(parallel.id, i) + (if spin then "_TVLx_A" else "")
        val fork = code.split(s"(?m)^L_${parallel.id}:")(1).split(s"(?m)^TVLx_dispatch_${parallel.id}:", 2)(0)
        for ((start, i) <- parallel.branches.zipWithIndex)
          assert(fork.contains(s"${branchPc(i + 1)} $assign $start;"))
        val guard = if spin then s"/* TVL step L_${jump.id} -> L_${parallel.breakExit} */"
                    else s"await ${branchPc(jump.scheduler._2)} = ${jump.id};"
        assert(code.contains(guard))
        val step = code.substring(code.indexOf(guard) + guard.length).trim.linesIterator.next()
        assert(step.contains(s"${loop.guardVarName} $assign 3;"))
        assert(step.contains(s"goto L_${parallel.breakExit}"))
      }
    } finally {
      Files.deleteIfExists(dir.resolve("Cancel.cfg"))
      Files.delete(dir)
    }
  }

  test("PlusCal emits a valid choice for parallel branches with a single position") {
    val source = "module Simple actor A { parallel { break } and {} }"
    val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    val dir = Files.createTempDirectory("tvl-single-position")
    try {
      val target = new PlusCal()
      target.setOutputFile(dir.resolve("Simple.tla").toString)
      val choices = target.translate(model.ir).linesIterator.map(_.trim).filter(Set("either", "or", "end either;"))
      assert(choices.toList == List("either", "or", "end either;"))
    } finally {
      Files.deleteIfExists(dir.resolve("Simple.cfg"))
      Files.delete(dir)
    }
  }

  test("Promela takes a matching receive or its fallback in one atomic step, including inside parallel") {
    val alts = """receive alts { M from B => { skip } N from C => { skip } otherwise => { skip } }"""
    for (body <- List(alts, s"parallel { $alts } and { skip }")) {
      val source = s"module Choices actor A { $body } actor B {} actor C {}"
      val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
      val branch = model.ir("A").values.collectFirst { case b: IRBranch => b }.get
      val target = new Promela()
      val code = target.translate(model.ir)
      val options = code.split("atomic \\{").tail.flatMap(_.takeWhile(_ != '}').split("::"))
      val (scheduler, arm) = branch.scheduler
      val parallel = scheduler != -1
      val branchPc = s"${target.getSchedVarName(scheduler, arm)}_TVLx_A"
      def advance(pc: Int): String = if parallel then s"$branchPc = $pc;" else s"goto L_$pc;"
      for (c <- branch.cases) {
        val q = target.getChannelName(c.queueName)
        val m = target.getMsgName(c.msg)
        assert(options.exists { step =>
          step.contains(s"$q ? $m") && step.contains(s"TVLx_received($q)") && step.contains(advance(c.bodyStart)) &&
            (!parallel || step.contains(s"$branchPc == ${branch.id} && $q ? [$m]"))
        })
      }
      assert(options.exists(s => s.contains("!(Q_A_B ? [MSG_M] || Q_A_C ? [MSG_N])") && s.contains(advance(branch.otherwise.get))))
    }
  }

  test("a zero-capacity Promela channel blocks sends even with a waiting receiver") {
    val source = "module Empty actor A { send M to B } actor B { receive M from A }"
    val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    val push = model.ir("A").values.collectFirst { case p: IRQueuePush => p }.get
    val target = new Promela()
    target.setChannelSizeLimit(0)
    val code = target.translate(model.ir)
    assert(code.contains(s"L_${push.id}: false;"))
    assert(code.contains("Q_B_A ? MSG_M"))
    assert(!code.contains("Q_B_A ! MSG_M"))
  }

  TestData.rules.foreach { tc =>
    tc.expectations.foreach { exp =>

      test(s"Instruction '${tc.constructName}' translates correctly to ${exp.targetName}") {
        val cs = CharStreams.fromString(tc.tvlCode)
        val res = FrontendPipeline.run(cs, debug = false)
        val translator: TargetTranslator = exp.targetName match {
          case "spin" => new Promela()
          case "tla" => new PlusCal()
          case _ => fail(s"Target '${exp.targetName}' is not supported for tests.")
        }
        val code = translator.translate(res.ir)
        exp.expectedPatterns.foreach { patternStr =>
          val regex = new Regex(patternStr.replaceAll("\\s+", "\\\\s+"))

          assert(
            regex.findFirstIn(code).isDefined,
            s"""|FAILED: Pattern not found in ${exp.targetName} output.
                |
                |Search Pattern: $patternStr
                |
                |Generated Code:
                |$code""".stripMargin
          )
        }
      }
    }
  }
}
