package Correctness

import org.scalatest.funsuite.AnyFunSuite

class ExpandSemanticsSpec extends AnyFunSuite {
  for (backend <- List("spin", "tla")) {
    test(s"$backend: Stop skips the remaining expand copies and exits repeat before sending Done") {
      val model =
        """module Poll
          |actor Poller {
          |  repeat 3 {
          |    expand [i in 1..3] {
          |      send Request to Worker[i]
          |      receive alts {
          |        Ack from Worker[i] => { skip }
          |        Stop from Worker[i] => { break }
          |      }
          |    }
          |  }
          |  send Done to Stopper
          |}
          |actors [i in 1..3] Worker { receive Request from Poller; send Ack to Poller }
          |instance Stopper of Worker[2] {
          |  receive Request from Poller
          |  send Stop to Poller
          |  receive Done from Poller
          |}
          |specs { ltl EarlyExit: "(F (Worker[1].ACTOR_END && Stopper.ACTOR_END)) && (G !Worker[3].ACTOR_END)"; }
          |""".stripMargin
      ModelChecker.check(backend, "Poll", model, capacity = 1, holds = true)
    }
  }
}
