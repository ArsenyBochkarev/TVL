package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline, Mangling}
import Translator.IR.{IRBranch, IRJump, IRQueuePush, IRSkip}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class ExpandSpec extends AnyFunSuite {
  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(source), debug = false)

  private def poll(body: String) = compile(
    s"""module Poll
       |actors [n in 1..2] Worker {}
       |actor A { start: $body }
       |specs { ltl P: "F A.start"; }
       |""".stripMargin)

  test("expand emits whole blocks in order with the same IR, labels and specs as explicit commands") {
    val model = poll("expand [i in 1..2] { send Request[i] to Worker[i]; receive Ack from Worker[i] }")
    assert(model == poll("send Request[1] to Worker[1]; receive Ack from Worker[1]; " +
                         "send Request[2] to Worker[2]; receive Ack from Worker[2]"))
    val ir = model.ir("A")
    assert(ir.size == 5 && ir(model.labels("A")("start")).isInstanceOf[IRQueuePush])
  }

  test("an empty expand leaves one labelled skip and discards a break without a target") {
    val model = poll("expand [i in 2..1] { break }; send Done to Worker[1]")
    assert(model == poll("skip; send Done to Worker[1]"))
    assert(model.ir("A")(model.labels("A")("start")).isInstanceOf[IRSkip])
  }

  test("an empty body in a nonempty range emits no steps and cannot move a label to a later command") {
    val body = "expand [i in 1..2] {} skip"
    assert(compile(s"module Empty actor A { $body }") == compile("module Empty actor A { skip }"))
    val error = intercept[FrontendException](poll(body))
    assert(error.getMessage.contains("label 'start' has no statement after expansion"), error.getMessage)
  }

  test("labels use one-based copy positions in source order, including nested and singleton ranges") {
    val source =
      """module Labels actor A {
        |    start: expand [i in 5..6] {
        |        sent: send M[i] to B
        |        choose { skip } or [j in 8..8] { reply: send N[i+j] to B }
        |    }
        |    expand [k in 1..0] { gone: skip }
        |} actor B {}
        |specs { ltl P: "F A.sent[2]"; ctl Q: "EF A.reply[1][2]"; }""".stripMargin
    val model = compile(source)
    val labels = model.labels("A")
    def sent(position: Int) = Mangling.label("sent", List(position))
    def reply(position: Int) = Mangling.label("reply", List(position, 2))
    assert(labels("start") == labels(sent(1)))
    for (position <- 1 to 2) {
      val first = model.ir("A")(labels(sent(position))).asInstanceOf[IRQueuePush]
      val nested = model.ir("A")(labels(reply(position))).asInstanceOf[IRQueuePush]
      assert(first.msg == Mangling.message("M", position + 4) && first.lineNumber == 3)
      assert(nested.msg == Mangling.message("N", position + 12) && nested.lineNumber == 4)
    }
    val formulas = model.userSpecs.map(s => s.name -> s.formula).toMap
    assert(formulas("P") == s"F A.${sent(2)}")
    assert(formulas("Q") == s"EF A.${reply(1)}")
    for ((ref, reason) <- List("sent" -> "A.sent requires indices", "sent[5]" -> "unknown label A.sent[5]",
                               "gone" -> "no index values exist")) {
      val error = intercept[FrontendException](compile(source.replace("A.sent[2]", s"A.$ref")))
      assert(error.getMessage.contains(reason), error.getMessage)
    }
  }

  test("expand and ranged choose share the module copy limit") {
    val error = intercept[FrontendException] {
      poll("expand [i in 5..6] { choose [j in 1..99999] { skip } }")
    }
    assert(error.getMessage.contains("100000 copies per module"), error.getMessage)
    assert(error.getMessage.contains("expand i=5"), error.getMessage)
  }

  test("expand bounds inherit family, receive and choice indices and retain cyclic addressing") {
    def ring(body: String) = compile(
      s"""module Ring
         |actor Source {}
         |actors [n in 1..3 cyclic] R {
         |    receive alts { Go[k in 1..2] from Source => {
         |        choose [j in 0..1] { $body }
         |    } }
         |}""".stripMargin)
    assert(ring("expand [i in n+k+j..n+k+j+1] { receive M[i] from R[i] }") ==
      ring("receive M[n+k+j] from R[n+k+j]; receive M[n+k+j+1] from R[n+k+j+1]"))
  }

  test("nested expand in an instance evaluates each inner range and repeat count in its own scope") {
    def model(body: String) = compile(s"module Nested actors [i in 1..3] N {} instance Head of N[1] { $body }")
    assert(model("expand [i in 1..2] { expand [j in 0..i-1] { repeat i+j { send T[j] to N[i+1] } } }") ==
      model("repeat 1 { send T[0] to N[2] } repeat 2 { send T[0] to N[3] } repeat 3 { send T[1] to N[3] }"))
    val error = intercept[FrontendException](model("expand [j in 0..i] { skip }"))
    assert(error.getMessage.contains("unbound index 'i'"), error.getMessage)
  }

  test("break in any copy exits the nearest repeat or parallel, skipping the remaining copies") {
    val body = "expand [i in 1..2] { receive alts { Ack from Worker[i] => { skip } Stop from Worker[i] => { break } } }"
    for (source <- List(
      s"parallel { repeat 3 { $body } done: skip } and { skip }",
      s"repeat 3 { parallel { $body } and { skip } done: skip }")) {
      val model = poll(source)
      val ir = model.ir("A")
      val exits = ir.values.collect { case b: IRBranch => ir(b.cases.last.bodyStart).asInstanceOf[IRJump].target }
      assert(exits.toList == List.fill(2)(model.labels("A")("done")))
    }
  }

  test("parallel blocks in successive copies have separate branches and break targets") {
    def fork(i: String) = s"parallel { receive M from Worker[$i] } and { break }"
    assert(poll(s"expand [i in 1..2] { ${fork("i")} }") == poll(s"${fork("1")} ${fork("2")}"))
  }

  test("expand rejects a nested parallel only when the range produces a copy") {
    def model(range: String) = poll(s"parallel { expand [i in $range] { parallel { skip } and { skip } } } and { skip }")
    assert(model("2..1") == poll("parallel { skip } and { skip }"))
    val error = intercept[FrontendException](model("1..1"))
    assert(error.getMessage.contains("nested parallel"), error.getMessage)
  }

  test("expand rejects invalid bounds, index capture and unscoped break") {
    val cases = List(
      "expand [i in -1..1] { skip }" -> "requires nonnegative bounds",
      "expand [i in 2..0-1] { skip }" -> "requires nonnegative bounds",
      "expand [i in 0..1/0] { skip }" -> "division or remainder by zero",
      "expand [i in i..2] { skip }" -> "unbound index 'i'",
      "expand [i in 1..2] { skip } repeat i { skip }" -> "unbound index 'i'",
      "expand [n in 0..1] { skip }" -> "index 'n' is already bound",
      "expand [i in 2..1] { expand [i in 1..2] { skip } }" -> "index 'i' is already bound",
      "choose [i in 1..2] { expand [i in 0..1] { skip } }" -> "index 'i' is already bound",
      "expand [i in 1..2] { receive alts { M[i in 0..1] from A[n] => {} } }" -> "index 'i' is already bound",
      "expand [i in 0..0] { break }" -> "break requires an enclosing repeat or parallel")
    for ((body, reason) <- cases) {
      val error = intercept[FrontendException](compile(s"module Bad actors [n in 1..1] A { $body }"))
      assert(error.getMessage.contains(reason), error.getMessage)
    }
  }
}
