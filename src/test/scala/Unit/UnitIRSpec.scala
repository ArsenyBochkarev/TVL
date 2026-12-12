package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline, TVIRReader}
import Translator.IR.IRJump
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

import scala.util.matching.Regex

/**
 * Unit tests suite for verifying IR translation of specific TVL language constructs.
 * Validates that elements like actors, loops, and parallel blocks produce the correct
 * IR case classes (e.g. `IRQueuePush`, `IRJump`, etc.).
 */
class UnitIRSpec extends AnyFunSuite {

  test("break targets the nearest repeat or parallel and survives a TVIR round-trip") {
    val source =
      """module Scopes
        |actor A {
        |    repeat 2 {
        |        parallel {
        |            repeat 3 { inner: break }
        |            afterInner: skip
        |        } and {
        |            choose { stopBranches: break } or { skip }
        |        }
        |        afterParallel: skip
        |        outer: break
        |    }
        |    afterOuter: skip
        |}""".stripMargin
    val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    val restored = TVIRReader.fromTVIRString(model.toTVIRString)
    val labels = restored.labels("A")
    for ((from, to) <- List("inner" -> "afterInner", "stopBranches" -> "afterParallel", "outer" -> "afterOuter")) {
      assert(restored.ir("A")(labels(from)).asInstanceOf[IRJump].target == labels(to), from)
    }
  }

  test("nested parallel is rejected even through a loop and a choice") {
    val inner = "parallel { skip } and { skip }"
    for (branch <- List(inner, s"repeat 2 { choose { $inner } or { skip } }")) {
      val source = s"module Invalid actor A { parallel { $branch } and { skip } }"
      val error = intercept[FrontendException] {
        FrontendPipeline.run(CharStreams.fromString(source), debug = false)
      }
      assert(error.getMessage.contains("parallel"))
    }
  }

  UnitTestData.rules.foreach { tc =>
    test(s"Instruction '${tc.constructName}' generates correct IR") {
      val cs = CharStreams.fromString(tc.tvlCode)
      val res = FrontendPipeline.run(cs, debug = false)

      // Convert IR to a string format for easy regex matching
      val irString = res.toActorsTVIRString

      tc.expectedPatterns.foreach { patternStr =>
        val regex = new Regex(patternStr)

        assert(
          regex.findFirstIn(irString).isDefined,
          s"""|FAILED: Pattern not found in IR output.
              |
              |Search Pattern: $patternStr
              |
              |Generated IR:
              |$irString""".stripMargin
        )
      }
    }
  }
}
