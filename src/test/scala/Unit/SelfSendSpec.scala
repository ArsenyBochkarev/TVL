package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline, Mangling}
import Translator.IR.{IRQueuePush, IRSkip}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class SelfSendSpec extends AnyFunSuite {
  private def compile(body: String) =
    FrontendPipeline.run(CharStreams.fromString("module Test\n" + body), debug = false)

  test("positive sends reject the sending actor after address resolution") {
    val cases = List(
      "actor A { send M to A }" -> "A",
      "actors [i in 1..3] R { send M to R[i] }" -> "R[1]",
      "actors [i in 1..3] R { send 2 M to R[2..3] }" -> "R[2]",
      "actors [i in 1..3 cyclic] R { send M to R[i+3] }" -> "R[1]",
      "actors [i in 1..1] R {} instance Head of R[1] { send M to Head }" -> "R[1]",
      "actors [i in 1..1] R {} instance Head of R[1] { send M to R[1] }" -> "R[1]",
      "actors [i in 1..3] R {} instance Head of R[2] { send M to R[1..3] }" -> "R[2]",
      "actor B {} actors [i in 1..2] R { receive alts { M[j in 1..2] from B => { send N to R[j] } } }" -> "R[1]"
    )
    for (source, sender) <- cases do
      val error = intercept[FrontendException](compile(source))
      assert(error.getMessage.contains("cannot send a message to itself"), source)
      assert(error.getMessage.contains(s"(in actor $sender)"), source)
      if source.contains("receive alts") then assert(error.getMessage.contains("receive alts j=1"), source)
  }

  test("zero-count sends and empty ranges produce only skips even within the same family") {
    val result = compile("""actors [i in 1..3] R {
                           |  one: send 0 M to R[i]
                           |  many: send 0 M to R[1..3]
                           |  empty: send M to R[2..1]
                           |}""".stripMargin)
    for i <- 1 to 3 do
      val actor = Mangling.actor("R", i)
      val instructions = result.ir(actor)
      assert(instructions.values.count(_.isInstanceOf[IRSkip]) == 5)
      assert(!instructions.values.exists(_.isInstanceOf[IRQueuePush]))
      for label <- List("one", "many", "empty") do
        assert(instructions(result.labels(actor)(label)).isInstanceOf[IRSkip])
  }
}
