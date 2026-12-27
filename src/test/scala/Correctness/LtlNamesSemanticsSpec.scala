package Correctness

import org.scalatest.funsuite.AnyFunSuite

class LtlNamesSemanticsSpec extends AnyFunSuite {
  test("SPIN accepts the init label from the recovery example in a remote reference") {
    val model =
      """module InitialLabel
        |actor Worker { init: skip }
        |specs { ltl AtStart: "Worker.init"; }
        |""".stripMargin
    ModelChecker.check("spin", "InitialLabel", model, capacity = 1, holds = true)
  }

  for (backend <- List("spin", "tla")) {
    for ((name, actor) <- List("LtlCollision" -> "G", "LtlControl" -> "A")) {
      test(s"$backend: F reaches the second indexed label of actor $actor") {
        val model =
          s"""module $name
             |actor $actor { expand [i in 1..2] { ready: skip } }
             |specs { ltl Ready: "F $actor.ready[2]"; }
             |""".stripMargin
        ModelChecker.check(backend, name, model, capacity = 1, holds = true)
      }
    }

    test(s"$backend: F and G can name actors and labels alongside temporal operators") {
      val model =
        """module LtlNames
          |actor F { skip; ready: skip }
          |actor A { skip; F: skip; G: skip }
          |specs { ltl Positions: "(F F.ready) && (F A.F) && G (A.F -> F A.G)"; }
          |""".stripMargin
      ModelChecker.check(backend, "LtlNames", model, capacity = 1, holds = true)
    }
  }
}
