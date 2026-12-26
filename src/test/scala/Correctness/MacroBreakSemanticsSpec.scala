package Correctness

import org.scalatest.funsuite.AnyFunSuite

class MacroBreakSemanticsSpec extends AnyFunSuite {
  for (backend <- List("spin", "tla")) {
    test(s"$backend: Thanks at position two skips the third client and restarts the scan at the first") {
      val model =
        """module Rounds
          |macro Serve(IDX: p) {
          |  send Request to Client[p]
          |  receive alts {
          |    Ack from Client[p] => { skip }
          |    Thanks from Client[p] => { break }
          |  }
          |}
          |actor Gateway {
          |  repeat 2 {
          |    repeat { expand [p in 1..3] { Serve(p) } }
          |  }
          |}
          |actors [i in 1..3] Client {
          |  repeat 2 { receive Request from Gateway; reply: send Ack to Gateway }
          |}
          |instance Stopper of Client[2] {
          |  repeat 2 { receive Request from Gateway; send Thanks to Gateway }
          |}
          |specs {
          |  ltl Restart: "(F (Gateway.ACTOR_END && Client[1].ACTOR_END && Stopper.ACTOR_END)) && (G !Client[3].reply)";
          |}
          |""".stripMargin
      ModelChecker.check(backend, "Rounds", model, capacity = 1, holds = true)
    }
  }
}
