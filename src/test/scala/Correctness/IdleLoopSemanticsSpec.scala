package Correctness

import org.scalatest.funsuite.AnyFunSuite

class IdleLoopSemanticsSpec extends AnyFunSuite {
  private val scenarios = List(
    ("Empty", "expand [i in 1..0] { Stop() }", "F A.ACTOR_END", false),
    ("Noop", "expand [i in 1..1] {}", "F A.ACTOR_END", false),
    ("NegControl", "expand [i in 1..0] { Stop() }", "G !A.ACTOR_END", true),
    ("LoopPlain", "skip", "G !A.ACTOR_END", true),
    ("RepeatStopped", "expand [i in 1..1] { Stop() }", "F A.ACTOR_END", true))

  for ((name, body, property, holds) <- scenarios) {
    test(s"SPIN searches the state space of $name and checks $property") {
      val model =
        s"""module $name
           |macro Stop() { break }
           |actor A { repeat { $body } }
           |specs { ltl Progress: "$property"; }""".stripMargin
      ModelChecker.check("spin", name, model, capacity = 1, holds = holds)
    }
  }

  test("SPIN observes each idle step while weak fairness lets another actor finish") {
    val model =
      """module IdleSteps
        |actor A { repeat { first: skip second: skip } }
        |actor B { skip }
        |specs { ltl Progress: "(G F A.first) && (G F A.second) && (F B.ACTOR_END)"; }""".stripMargin
    ModelChecker.check("spin", "IdleSteps", model, capacity = 1, holds = true)
  }
}
