package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline, Mangling}
import Translator.IR.{IRBranch, IRChoice, IRJump, IRQueuePop, IRQueuePush}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class RangedChooseSpec extends AnyFunSuite {
  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(source), debug = false)

  private def label(name: String, path: Int*) = Mangling.label(name, path.toList.map(i => BigInt(i)))

  test("ranged and ordinary groups produce one choice with the same IR, labels and specs as explicit alternatives") {
    def model(groups: String) = compile(
      s"""module Requests
         |actors [n in 1..6] N {}
         |actor Coordinator {}
         |actor A { start: choose $groups or { cancel: send Cancel to Coordinator } }
         |specs { ltl P: "F A.start"; ctl Q: "EF A.cancel"; }
         |""".stripMargin)
    val ranged = model(
      """[i in 1..2] { send Request to N[i]; receive Ack from N[i] }
        |or [i in 5..6] { send Notify to N[i] }""".stripMargin)
    val explicit = model(
      """{ send Request to N[1]; receive Ack from N[1] } or { send Request to N[2]; receive Ack from N[2] }
        |or { send Notify to N[5] } or { send Notify to N[6] }""".stripMargin)
    assert(ranged == explicit)
    val choice = ranged.ir("A")(ranged.labels("A")("start")).asInstanceOf[IRChoice]
    assert(choice.branches.size == 5 && choice.branches.last == ranged.labels("A")("cancel"))
  }

  test("empty groups disappear and singleton and overlapping ranges keep every alternative in order") {
    def model(groups: String) = compile(s"module Groups actor A { choose $groups } actor B {}")
    val empty = "[i in 2..1] { break }"
    assert(model(s"$empty or { skip } or $empty or { skip } or $empty") == model("{ skip } or { skip }"))
    assert(model("{ skip } or [i in 0..0] { send T[i] to B } or [i in 0..1] { send T[i] to B }") ==
      model("{ skip } or { send T[0] to B } or { send T[0] to B } or { send T[1] to B }"))
  }

  test("copied choice labels use positions across all groups, including ordinary branches and skipping empty ranges") {
    val source =
      """module Labels
        |actor A {
        |    pick: choose [i in 5..6] { hit: skip }
        |          or { cancel: skip }
        |          or [i in 2..1] { gone: skip }
        |          or [i in 5..5] { hit: skip }
        |}
        |specs { ltl P: "F A.hit[1]"; ctl Q: "E[A.pick U A.hit[2+2]]"; }""".stripMargin
    val model = compile(source)
    val labels = model.labels("A")
    val choice = model.ir("A")(labels("pick")).asInstanceOf[IRChoice]
    val names = List(label("hit", 1), label("hit", 2), "cancel", label("hit", 4))
    assert(labels.keySet == names.toSet + "pick")
    assert(choice.branches == names.map(labels))
    val formulas = model.userSpecs.map(s => s.name -> s.formula).toMap
    assert(formulas("P") == s"F A.${label("hit", 1)}")
    assert(formulas("Q") == s"E[A.pick U A.${label("hit", 4)}]")

    for ((ref, reason) <- List("hit" -> "A.hit requires indices", "hit[3]" -> "unknown label A.hit[3]",
                               "gone" -> "no index values exist")) {
      val error = intercept[FrontendException](compile(source.replace("A.hit[1]", s"A.$ref")))
      assert(error.getMessage.contains(reason), error.getMessage)
    }
  }

  test("a range limits the number of copies, independently of the size of its indices") {
    def model(groups: String) = compile(s"module Large actor A { choose $groups } actor B {}")
    assert(model("[i in 2147483648..2147483649] { repeat i%2 { send T[i] to B } }") ==
      model("{ repeat 0 { send T[2147483648] to B } } or { repeat 1 { send T[2147483649] to B } }"))

    val error = intercept[FrontendException] {
      model("[i in 1..2] { choose [j in 1..99999] { skip } }")
    }
    val message = error.getMessage
    assert(message.contains("100000 copies per module") && message.contains("1..99999"), message)
    assert(message.contains("choose i=1") && message.contains("in actor A"), message)
  }

  test("a specialization chooses a blocking receive before its nested choice and break exits the enclosing loop") {
    val model = compile(
      """module Nested
        |actors [n in 1..3] N {}
        |instance A of N[1] {
        |    repeat {
        |        pick: choose [i in 2..3] {
        |            receive TOK from N[i]
        |            choose [j in 0..i-1] { reply: send Ack[j] to N[i]; break }
        |        }
        |    }
        |    done: skip
        |}
        |instance Source of N[2] { send TOK to A }""".stripMargin)
    val a = Mangling.actor("N", 1)
    val ir = model.ir(a)
    val labels = model.labels(a)
    val outer = ir(labels("pick")).asInstanceOf[IRChoice]
    assert(outer.branches.size == 2)
    for ((start, i) <- outer.branches.zip(2 to 3)) {
      val peer = Mangling.actor("N", i)
      val pop = ir(start).asInstanceOf[IRQueuePop]
      assert(pop.queueName == s"Q[$a][$peer]" && pop.lineNumber == 6)
      val inner = ir(pop.next).asInstanceOf[IRChoice]
      assert(inner.branches.size == i)
      for ((entry, j) <- inner.branches.zipWithIndex) {
        assert(entry == labels(label("reply", i - 1, j + 1)))
        val push = ir(entry).asInstanceOf[IRQueuePush]
        assert(push.msg == Mangling.message("Ack", j) && push.queueName == s"Q[$peer][$a]")
        assert(ir(push.next).asInstanceOf[IRJump].target == labels("done"))
      }
    }
  }

  test("a choice inherits family and receive indices and wraps only references to its own cyclic family") {
    val model = compile(
      """module Ring
        |actor P {}
        |actors [i in 1..3 cyclic] N {
        |    receive alts { Go[k in 1..2] from P => {
        |        pick: choose [j in i+k..i+k+1] {
        |            receive alts { T[m in j..j+1] from N[j] => { seen: skip } }
        |        }
        |    } }
        |}""".stripMargin)
    for (i <- 1 to 3; k <- 1 to 2) {
      val actor = Mangling.actor("N", i)
      val ir = model.ir(actor)
      val pick = model.labels(actor)(label("pick", k))
      val choice = ir(pick).asInstanceOf[IRChoice]
      assert(choice.branches.size == 2)
      for ((start, offset) <- choice.branches.zipWithIndex) {
        val j = i + k + offset
        val branch = ir(start).asInstanceOf[IRBranch]
        val peer = Mangling.actor("N", (j - 1) % 3 + 1)
        assert(branch.cases.forall(_.queueName == s"Q[$actor][$peer]"))
        assert(branch.cases.map(_.msg) == List(Mangling.message("T", j), Mangling.message("T", j + 1)))
        val seen = (1 to 2).map(m => model.labels(actor)(label("seen", k, offset + 1, m)))
        assert(branch.cases.map(_.bodyStart) == seen)
      }
    }

    for (decl <- List("actor A", "instance A of N[1]")) {
      val error = intercept[FrontendException] {
        compile(s"module Ring actors [i in 1..3 cyclic] N {} $decl { choose [j in 3..4] { receive T from N[j] } }")
      }
      assert(error.getMessage.contains("N[4] outside family bounds 1..3"), error.getMessage)
    }
  }

  test("choose requires two alternatives after expansion and reports the count and evaluated bounds") {
    val cases = List(
      ("{ skip }", 1, ""),
      ("[i in 2..1] { skip }", 0, "2..1"),
      ("[i in 1..2-1] { skip }", 1, "1..1"),
      ("{ skip } or [i in 3..1] { skip }", 1, "3..1"))
    for ((groups, count, bounds) <- cases) {
      val error = intercept[FrontendException](compile(s"module Short actor A { choose $groups }"))
      val message = error.getMessage
      assert(message.contains("choose must have at least two alternatives") && message.contains(s"got $count"), message)
      if bounds.nonEmpty then assert(message.contains(bounds), message)
    }
  }

  test("choose rejects a nested parallel only when its alternative survives expansion") {
    def model(groups: String) = compile(s"module Nesting actor A { parallel { choose $groups } and { skip } }")
    def groups(range: String) = s"[i in $range] { parallel { skip } and { skip } } or { skip } or { skip }"
    assert(model(groups("2..1")) == model("{ skip } or { skip }"))
    val error = intercept[FrontendException](model(groups("1..1")))
    assert(error.getMessage.contains("nested parallel"), error.getMessage)
  }

  test("choice indices are local, bounds are nonnegative and structural checks cover nested and empty groups") {
    val cases = List(
      "choose [i in -1..1] { skip }" -> "requires nonnegative bounds",
      "choose [i in 0..1/0] { skip }" -> "division or remainder by zero",
      "choose [i in 2..0-1] { skip } or { skip } or { skip }" -> "requires nonnegative bounds",
      "choose [i in i..2] { skip }" -> "unbound index 'i'",
      "choose [i in 1..2] { skip } or { repeat i { skip } }" -> "unbound index 'i'",
      "choose [i in 1..2] { skip } or [j in 0..i] { skip }" -> "unbound index 'i'",
      "choose [i in 1..2] { skip } repeat i { skip }" -> "unbound index 'i'",
      "choose [n in 1..2] { skip }" -> "index 'n' is already bound",
      "choose [i in 2..1] { choose [i in 1..2] { skip } } or {} or {}" -> "index 'i' is already bound",
      "choose [i in 1..2] { receive alts { M[i in 1..2] from A[n] => {} } }" -> "index 'i' is already bound",
      "receive alts { M[i in 1..2] from A[n] => { choose [i in 1..2] { skip } } }" -> "index 'i' is already bound",
      "choose [i in 1..2] { here: skip; here: skip }" -> "ambiguous label A[1].here[1]",
      "choose [i in 1..2] { break }" -> "break requires an enclosing repeat or parallel",
      "choose [i in 1..2] { send T to A[i] }" -> "cannot send a message to itself")
    for ((body, reason) <- cases) {
      val error = intercept[FrontendException](compile(s"module Bad actors [n in 1..1] A { $body }"))
      assert(error.getMessage.contains(reason), error.getMessage)
    }
  }
}
