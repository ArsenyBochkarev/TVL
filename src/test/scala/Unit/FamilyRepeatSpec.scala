package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline, Mangling}
import Translator.IR.IRJumpGuard
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class FamilyRepeatSpec extends AnyFunSuite {
  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(source), debug = false)

  test("repeat uses the current family index and the indices of each copied receive branch") {
    val model = compile(
      """module Counts
        |actor Source {}
        |actors [i in 0..2] R {
        |  repeat i { skip }
        |  receive alts { M[j in 1..2] from Source => { repeat (i+1)*j { skip } } }
        |}
        |""".stripMargin)
    for (i <- 0 to 2) {
      val instructions = model.ir(Mangling.actor("R", i)).values
      val counts = instructions.collect { case g: IRJumpGuard => g.iterations }.toList.sorted
      assert(counts == List(i, i + 1, (i + 1) * 2))
    }
  }

  test("repeat rejects negative results, counts outside the IR integer range, and unbound indices") {
    val cases = List(
      ("actors [i in 1..2] R { repeat 1-i { skip } }", "repeat count must be nonnegative (got -1)", "R[2]"),
      ("actors [i in 1..1] R { repeat 2147483647+i { skip } }", "repeat count exceeds 2147483647", "R[1]"),
      ("actors [i in 1..1] R {} instance Head of R[1] { repeat i { skip } }", "unbound index 'i'", "R[1]"))
    for ((declarations, reason, actor) <- cases) {
      val error = intercept[FrontendException](compile("module Counts\n" + declarations))
      assert(error.getMessage.contains(reason))
      assert(error.getMessage.contains(s"in actor $actor"))
    }
  }
}
