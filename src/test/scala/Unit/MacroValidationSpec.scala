package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class MacroValidationSpec extends AnyFunSuite {
  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(s"module Test $source"), debug = false)

  private def reject(source: String, reasons: String*): Unit = withClue(source) {
    val error = intercept[FrontendException](compile(source))
    for (reason <- reasons) assert(error.getMessage.contains(reason), error.getMessage)
  }

  test("macro definitions are unique, nonempty and checked even when unused") {
    val cases = List(
      "macro M() { skip } macro M(IDX: x) { skip }" -> "duplicate macro 'M'",
      "macro M(ACT: x, IDX: x) { skip }" -> "duplicate parameter 'x'",
      "macro M() {}" -> "nonempty body",
      "macro M() { choose [i in 0..1] { inner: skip } }" -> "labels are forbidden",
      "macro M() { expand [i in 1..0] { M() } }" -> "macro calls are forbidden",
      "macro M() { choose { skip } or { N() } } macro N() { skip }" -> "macro calls are forbidden",
      "macro M() { N() } macro N() { M() }" -> "macro calls are forbidden",
      "macro M(IDX: i) { expand [i in 0..1] { skip } }" -> "index 'i' is already bound")
    for ((source, reason) <- cases) reject(source, reason)
  }

  test("the grammar requires a category for each formal and accepts only references and expressions as arguments") {
    for (params <- List("ACT: peer, other", "i", "INT: i", "ACT peer"))
      reject(s"macro M($params) { skip }")
    reject("macro M() { macro N() { skip } }")
    reject("actor A { macro M() { skip } }")
    for (arg <- List("R[1..3]", "M[i in 1..2]", "1..2", "{ skip }", "A.done", "\"F A.done\"", "N()"))
      reject(s"macro M(MSG: token) { skip } actor A { M($arg) }")
  }

  test("argument count, category and scalar values are checked at the call site") {
    val definition = "macro M(ACT: a, MSG: m, IDX: n) { skip } actors [k in 1..2] N {}"
    val cases = List(
      "Missing()" -> "unknown macro 'Missing'",
      "M(A, Foo)" -> "expects 3 arguments, got 2",
      "M(A, Foo, 1, 2)" -> "expects 3 arguments, got 4",
      "M(1, Foo, 2)" -> "expected ACT",
      "M(A, 1+2, 2)" -> "expected MSG",
      "M(A, Foo, N[1])" -> "expected IDX",
      "M(B, Foo, 2)" -> "unknown actor 'B'",
      "M(N, Foo, 2)" -> "family 'N' requires an index",
      "M(N[3], Foo, 2)" -> "outside family bounds",
      "M(A, Foo[-1], 2)" -> "requires a nonnegative index",
      "M(A, Foo, 1/0)" -> "division or remainder by zero",
      "M(A, Foo, i)" -> "unbound index 'i'")
    for ((call, reason) <- cases) reject(s"$definition actor A { $call }", reason, "in actor A")
  }

  test("parameters can only replace references or index expressions of their own category") {
    val cases = List(
      "send a to A" -> "ACT parameter 'a'",
      "receive m from m" -> "MSG parameter 'm'",
      "send n to a" -> "IDX parameter 'n'",
      "repeat a { skip }" -> "ACT parameter 'a'",
      "send m[2] to a" -> "must replace a whole reference",
      "receive m from a[0]" -> "must replace a whole reference",
      "send m to a[1..2]" -> "must replace a whole reference",
      "receive alts { m[i in 1..2] from a => {} }" -> "must replace a whole reference",
      "receive alts { m from a[i in 1..2] => {} }" -> "must replace a whole reference")
    for ((body, reason) <- cases) reject(s"macro M(ACT: a, MSG: m, IDX: n) { $body }", reason)
  }

  test("a macro must receive every caller index it uses and local indices cannot escape") {
    for (body <- List("send T[i] to B", "expand [j in 1..i] { skip }", "choose [j in i..2] { skip }",
                      "receive alts { M[j in 1..i] from B => {} }", "expand [i in 1..2] { skip } repeat i { skip }"))
      reject(s"macro M() { $body } actor B {} actors [i in 1..2] N { M() }", "unbound index 'i'")
    reject("macro M() { expand [j in 1..2] { skip } } actor A { M() repeat j { skip } }", "unbound index 'j'")
  }

  test("IDX arguments are integers with numeric checks at the point of use") {
    val prefix = "macro M(IDX: n) { send T[n+1] to B } actor B {}"
    assert(compile(s"$prefix actor A { M(-1) }") == compile("actor B {} actor A { send T[0] to B }"))
    reject(s"$prefix actor A { M(-2) }", "message T[-1]", "macro 'M'")
    reject("macro M(IDX: n) { repeat n { skip } } actor A { M(-1) }", "repeat count must be nonnegative")
  }

  test("errors in a concrete copy retain the definition, call site, caller index and actor") {
    reject("""macro Send(ACT: a) {
             |    send M to a
             |}
             |actors [i in 1..2] R {
             |    expand [j in 1..2] { Send(R[j]) }
             |}""".stripMargin, "cannot send a message to itself", "line 2:", "line 5:", "macro 'Send'", "j=1", "in actor R[1]")
  }

  test("calls count toward the same copy limit as ranged blocks") {
    reject("macro M() { skip } actor A { expand [i in 1..100000] { M() } }",
      "macro 'M'", "100000 copies per module", "expand i=1")
  }
}
