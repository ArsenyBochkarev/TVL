package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline, TVIRReader}
import Translator.IR.*
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

import scala.util.matching.Regex

/**
 * Unit tests suite for verifying IR translation of specific TVL language constructs.
 * Validates that elements like actors, loops, and parallel blocks produce the correct
 * IR case classes (e.g. `IRQueuePush`, `IRJump`, etc.).
 */
class UnitIRSpec extends AnyFunSuite {

  test("terminal choices enter actor end on their last source step") {
    val source =
      """module FinalBranches
        |actor B {}
        |actor A {
        |  choose {} or {
        |    recv: receive alts {
        |      M from B => {}
        |      N from B => { sendLast: send Ack to B }
        |      otherwise => { keep: skip }
        |    }
        |  } or { repeat { stop: break } }
        |    or { guard: repeat 2 { skip } }
        |    or { fork: parallel { left: skip } and { skip } }
        |}""".stripMargin
    val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    val restored = TVIRReader.fromTVIRString(model.toTVIRString)
    val ir = restored.ir("A")
    val labels = restored.labels("A")
    val end = ir.values.collectFirst { case e: IREnd => e.id }.get
    assert(ir(ir.keys.min).asInstanceOf[IRChoice].branches.head == end)
    val recv = ir(labels("recv")).asInstanceOf[IRBranch]
    assert(recv.cases.map(_.bodyStart) == List(end, labels("sendLast")))
    assert(recv.otherwise.contains(labels("keep")))
    assert(ir(labels("sendLast")).asInstanceOf[IRQueuePush].next == end)
    assert(ir(labels("keep")).asInstanceOf[IRSkip].next == end)
    assert(ir(labels("stop")).asInstanceOf[IRJump].target == end)
    assert(ir(labels("guard")).asInstanceOf[IRJumpGuard].next == end)
    assert(ir(labels("fork")).asInstanceOf[IRParallelExec].breakExit == end)
    val barrier = ir(ir(labels("left")).asInstanceOf[IRSkip].next).asInstanceOf[IRParallelEnd]
    assert(barrier.joinPc == end)
  }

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
