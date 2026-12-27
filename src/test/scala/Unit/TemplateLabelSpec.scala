package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline, Mangling}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class TemplateLabelSpec extends AnyFunSuite {
  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(source), debug = false)

  test("reserved labels are checked before expansion even without a partner or specs") {
    val names = List("fail_x", "FaIL_x", "start_x", "START_x", "expired_msg_Ping", "Ping_loss_detected", "fail_TVLx")
    for (name <- names; range <- List("1..0", "1..1", "1..2")) {
      val source = s"module Labels actor A { expand [i in $range] { $name: skip } }"
      val error = intercept[FrontendException](compile(source)).getMessage
      assert(error.contains(s"ambiguous reserved label '$name' in a copied block"), error)
    }
  }

  test("ranged and shared branches pass the copy index through nested ordinary blocks") {
    val cases = List(
      "choose [i in 1..2] { fail_x: skip }",
      "choose { skip } or [i in 1..1] { fail_x: skip }",
      "receive alts { M[j in 1..0] from B[1] => { fail_x: skip } N from B[2] => {} }",
      "receive alts { M from B[j in 1..2] => { fail_x: skip } }",
      "receive alts { M from B[1] => N from B[2] => { fail_x: skip } }",
      "expand [i in 1..2] { repeat 0 { choose { skip } or { fail_x: skip } } }",
      "choose [i in 1..2] { receive alts { M from B[i] => {} otherwise => { fail_x: skip } } }")
    for (body <- cases) withClue(body) {
      val error = intercept[FrontendException](compile(s"module Labels actors [k in 1..2] B {} actor A { $body }"))
      assert(error.getMessage.contains("ambiguous reserved label 'fail_x'"), error.getMessage)
    }
  }

  test("ordinary indexed labels support explicit pairings in expand and choose") {
    for (kind <- List("expand", "choose")) {
      val result = compile(
        s"""module Paired
           |actor A {
           |    $kind [i in 1..2] {
           |        fault: Expired_msg_Ping: skip
           |        resumed: Ping_Loss_detected: skip
           |    }
           |}
           |specs { ltl Paired: "G (A.fault[1] -> F A.resumed[1]) && G (A.fault[2] -> F A.resumed[2])"; }
           |""".stripMargin)
      val formulas = result.userSpecs.map(s => Mangling.displayText(s.formula))
      assert(formulas == List("G (A.fault[1] -> F A.resumed[1]) && G (A.fault[2] -> F A.resumed[2])"))
    }
  }

  test("family and instance labels on statements and in ordinary branches retain recovery pairing") {
    val result = compile(
      """module Recovery
        |macro Work() { skip }
        |actors [i in 1..2] B {}
        |actors [i in 1..2] A {
        |    FaIl_x: expand [j in 1..2] { skip }
        |    START_y: Work()
        |}
        |instance Head of A[1] {
        |    fail_x: choose [j in 1..2] { skip } or { start_y: send M to B[1..2] }
        |    receive alts { M from B[1] => { start_z: skip } }
        |}
        |specs { RecoveryProperty; }""".stripMargin)
    assert(result.userSpecs.map(s => Mangling.displayText(s.formula)).toSet == Set(
      "[] (A[1].fail_x -> <> A[1].start_y)",
      "[] (A[1].fail_x -> <> A[1].start_z)",
      "[] (A[2].FaIl_x -> <> A[2].START_y)"))
  }

  test("loss detection matches exact message names across different actors, including escaped labels") {
    val result = compile(
      """module Loss
        |actor A { expired_msg_TVLxPing: skip TVLxPing_loss_detected: skip }
        |actor B { TVLxPing_loss_detected: skip TVLxping_loss_detected: skip }
        |specs { LossDetectionProperty; }""".stripMargin)
    assert(result.userSpecs.map(s => Mangling.displayText(s.formula)) ==
      List("[] (A.expired_msg_TVLxPing -> <>(B.TVLxPing_loss_detected))"))
  }
}
