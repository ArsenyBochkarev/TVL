package Target

import Translator.Frontend.{FrontendPipeline, FrontendResult, TVIRReader}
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

      val steps = code.split("""\bgoto L_\d+;""").toList
      for (client <- List("Client1", "Client2")) {
        val channel = s"Q_Gateway_$client"
        val sent = s"send_${channel}_MSG_PayReq"
        val received = s"recv_${channel}_MSG_PayReq"
        val queue = s"""channels["$channel"]"""
        assert(code.contains(s"$sent = FALSE"))
        assert(code.contains(s"$received = FALSE"))
        assert(property.contains(s"($sent ~> $received)"))
        assert(steps.exists(s => s.contains(s"""Append($queue, "MSG_PayReq")""") && s.contains(s"$sent := TRUE")))
        val receiveSteps = steps.filter(_.contains(s"Tail($queue)"))
        assert(receiveSteps.nonEmpty)
        assert(steps.filter(_.contains(s"$received := TRUE")) == receiveSteps)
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
    for (target <- List(new PlusCal(), new Promela())) {
      val (_, property) = translateDelivery(source, target)
      for (msg <- List("PayReq", "Thanks")) {
        assert(property.contains(s"send_Q_Gateway_Client_MSG_$msg"))
        assert(property.contains(s"recv_Q_Gateway_Client_MSG_$msg"))
      }
    }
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
