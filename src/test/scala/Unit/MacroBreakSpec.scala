package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline}
import Translator.IR.{IRBranch, IRJump}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class MacroBreakSpec extends AnyFunSuite {
  private val stop = "macro Stop() { break }"

  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(source), debug = false)

  private def model(body: String, definitions: String = "") =
    compile(s"module Scopes $definitions actor A { $body } actor B {}")

  test("an unused macro may contain a free break") {
    assert(model("skip", stop) == model("skip"))
  }

  test("a free break reports the definition and the specific call without an enclosing block") {
    val error = intercept[FrontendException] {
      compile(s"""module Scopes
                 |$stop
                 |actor A {
                 |  repeat { Stop() }
                 |  Stop()
                 |}""".stripMargin)
    }
    val message = error.getMessage
    for (part <- List("break requires an enclosing repeat or parallel", "in actor A", "Stop", "line 2:", "line 5:"))
      assert(message.contains(part), message)
  }

  test("a free break preserves both caller and macro indices with the same spelling") {
    val error = intercept[FrontendException] {
      model("expand [i in 5..6] { Stop(i+1) }", "macro Stop(IDX: n) { expand [i in n..n] { break } }")
    }
    val message = error.getMessage
    for (part <- List("caller i=5", "local n=6", "local i=6")) assert(message.contains(part), message)
  }

  test("each call exits its nearest repeat or parallel, skipping later commands in that block") {
    def body(exit: String) =
      s"""repeat 2 {
         |  repeat { inner: $exit; skip } ready: send Ready to B
         |  parallel { repeat { local: $exit } resume: skip }
         |    and { cancel: $exit } and { receive M from B }
         |  joined: skip; outer: $exit
         |} done: skip""".stripMargin.replace('\n', ' ')
    val actual = model(body("Stop()"), stop)
    assert(actual == model(body("break")))
    val labels = actual.labels("A")
    for ((from, to) <- List("inner" -> "ready", "local" -> "resume", "cancel" -> "joined", "outer" -> "done")) {
      assert(actual.ir("A")(labels(from)).asInstanceOf[IRJump].target == labels(to), from)
    }
  }

  test("a macro's own repeat and parallel catch their breaks before the caller's repeat") {
    def waitForStop(peer: String) =
      s"repeat { receive alts { Stop from $peer => { break } Data from $peer => { skip } } }"
    val race = "parallel { break } and { receive M from B }"
    val definitions = s"macro WaitForStop(ACT: peer) { ${waitForStop("peer")} } macro Race() { $race }"
    val actual = model("repeat { WaitForStop(B); next: Race(); ready: send Ready to B }", definitions)
    assert(actual == model(s"repeat { ${waitForStop("B")} next: $race ready: send Ready to B }"))
  }

  test("ranged choices pass free breaks through to the surrounding repeat") {
    val actual = model("repeat { choose [i in 1..2] { send M[i] to B; Stop() } } done: skip", stop)
    assert(actual == model("repeat { choose { send M[1] to B; break } or { send M[2] to B; break } } done: skip"))
  }

  test("only surviving copies of a free break need an enclosing block") {
    val empty = List(
      "start: expand [i in 2..1] { Stop() }" -> "start: skip",
      "choose [i in 2..1] { Stop() } or { skip } or { skip }" -> "choose { skip } or { skip }",
      "receive alts { M[i in 2..1] from B => { Stop() } N from B => { skip } }" ->
        "receive alts { N from B => { skip } }")
    for ((body, remaining) <- empty) assert(model(body, stop) == model(remaining))

    val conditional = "macro MaybeStop(IDX: n) { expand [i in 1..n] { break } }"
    assert(model("MaybeStop(0)", conditional) == model("skip"))
    val error = intercept[FrontendException](model("MaybeStop(1)", conditional))
    assert(error.getMessage.contains("break requires an enclosing repeat or parallel"), error.getMessage)
  }

  test("discarded calls and empty ranges inside macros leave no nested parallel in Core-TVL") {
    val fork = "parallel { skip } and { skip }"
    def outer(branch: String) = s"parallel { $branch } and { skip }"
    val empty = List(
      "expand [i in 2..1] { Fork() }" -> "skip",
      "choose [i in 2..1] { Fork() } or { skip } or { skip }" -> "choose { skip } or { skip }",
      "receive alts { M[i in 2..1] from B => { Fork() } N from B => { skip } }" ->
        "receive alts { N from B => { skip } }")
    for ((branch, remaining) <- empty)
      assert(model(outer(branch), s"macro Fork() { $fork }") == model(outer(remaining)))

    val conditional = s"macro MaybeFork(IDX: n) { expand [j in 1..n] { $fork } }"
    assert(model(outer("MaybeFork(0)"), conditional) == model(outer("skip")))
    assert(model("skip", s"macro Unused() { ${outer(fork)} }") == model("skip"))
  }

  test("surviving nested parallel reports the inner block and its macro call") {
    val fork = "parallel { skip } and { skip }"
    for (branch <- List("Fork()", "expand [i in 1..1] { Fork() }");
         body <- List(fork, s"expand [j in 1..1] { $fork }")) {
      val error = intercept[FrontendException] {
        compile(s"""module Scopes
                   |macro Fork() { $body }
                   |actor A { parallel { $branch } and { skip } }
                   |actor B {}""".stripMargin)
      }
      for (part <- List("nested parallel", "in actor A", "Fork", "line 2:", "line 3:"))
        assert(error.getMessage.contains(part), error.getMessage)
    }
  }

  test("both direct and fallback Thanks in every Serve copy exit the current Gateway scan") {
    def serve(p: String) =
      s"""receive alts {
         |  PayReq from Client[$p] => { send PayReq[$p] to Broker }
         |  Thanks from Client[$p] => { break }
         |  otherwise => {
         |    receive alts {
         |      PayReq from Client[j in 1..12] => { send PayReq[j] to Broker }
         |      Thanks from Client[j in 1..12] => { break }
         |    }
         |  }
         |}""".stripMargin.replace('\n', ' ')
    def gateway(scan: String, definition: String = "") = compile(
      s"module Payments $definition actor Broker {} actors [i in 1..12] Client {} " +
      s"actor Gateway { round: repeat 12 { repeat { $scan } } send Thanks to Broker }")
    val actual = gateway("expand [p in 1..12] { Serve(p) }", s"macro Serve(IDX: p) { ${serve("p")} }")
    assert(actual == gateway((1 to 12).map(p => serve(p.toString)).mkString(" ")))
    val ir = actual.ir("Gateway")
    val exits = for {
      branch <- ir.values.toList.collect { case b: IRBranch => b }
      header <- branch.cases if header.msg == "Thanks"
    } yield ir(header.bodyStart).asInstanceOf[IRJump].target
    assert(exits.size == 12 * (1 + 12) && exits.distinct.size == 1)
    assert(ir(exits.head).asInstanceOf[IRJump].target == actual.labels("Gateway")("round"))
  }
}
