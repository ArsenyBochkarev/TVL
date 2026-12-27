package Correctness

import org.scalatest.funsuite.AnyFunSuite

class ActorEndSemanticsSpec extends AnyFunSuite {
  for (backend <- List("spin", "tla")) {
    for ((label, body) <- List(
      "ready" -> "ready: receive Ack from B",
      "ready[1]" -> "expand [i in 1..2] { ready: Wait(B, Ack[i]) }")) {
      for ((property, holds) <- List(s"A.$label -> F A.ACTOR_END" -> false, s"G A.$label" -> true)) {
        test(s"$backend observes the first blocked receive at depth zero in $property") {
          val model =
            s"""module Initial
               |macro Wait(ACT: a, MSG: m) { receive m from a }
               |actor A { $body }
               |actor B {}
               |specs { ltl AtStart: "$property"; }""".stripMargin
          ModelChecker.check(backend, "Initial", model, capacity = 1, holds = holds)
        }
      }
    }

    test(s"$backend publishes empty and conditional actor endings at their source positions") {
      val model =
        """module FinalSend
          |actor Idle {}
          |actor Starter { send Start to Source }
          |actor Source {
          |  receive alts {
          |    Start from Starter => { choose { send M to Sink } or { send M to Sink } }
          |  }
          |}
          |actor Sink { receive M from Source; received: skip }
          |specs {
          |  ltl Order: "Idle.ACTOR_END && !Source.ACTOR_END && (F Sink.received) && (G (Sink.received -> Source.ACTOR_END))";
          |}
          |""".stripMargin
      ModelChecker.check(backend, "FinalSend", model, capacity = 1, holds = true)
    }

    test(s"$backend publishes the last receive before the sender can reuse its queue space") {
      val model =
        """module FinalReceive
          |actor Source { send First to Sink; send Second to Sink }
          |actor Sink { receive alts { First from Source => {} } }
          |specs { ltl Order: "(F Source.ACTOR_END) && (G (Source.ACTOR_END -> Sink.ACTOR_END))"; }
          |""".stripMargin
      ModelChecker.check(backend, "FinalReceive", model, capacity = 1, holds = true)
    }

    for (tail <- List("skip", "break")) {
      test(s"$backend keeps a $tail after the last send observable") {
        val body = if tail == "break" then "repeat { send M to Sink; break }" else "send M to Sink; skip"
        val model =
          s"""module Pending
             |actor Source { $body }
             |actor Sink { receive M from Source; received: skip }
             |specs { ltl TooEarly: "G (Sink.received -> Source.ACTOR_END)"; }
             |""".stripMargin
        ModelChecker.check(backend, "Pending", model, capacity = 1, holds = false)
      }
    }
  }
}
