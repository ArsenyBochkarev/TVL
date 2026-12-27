package Correctness

import org.scalatest.funsuite.AnyFunSuite

class RecoveryPairingSpec extends AnyFunSuite {
  for (backend <- List("spin", "tla"); (name, block) <- List("RecoveryPaired" -> "expand", "ChooseRecoveryPaired" -> "choose")) {
    test(s"$backend: explicit recovery pairs refer to the same $block copy") {
      val source =
        s"""module $name
           |actor A {
           |    $block [i in 1..2] {
           |        fault: skip
           |        resumed: skip
           |    }
           |}
           |specs {
           |    ltl Paired: "G (A.fault[1] -> F A.resumed[1]) && G (A.fault[2] -> F A.resumed[2])";
           |}""".stripMargin
      ModelChecker.check(backend, name, source, capacity = 1, holds = true)
    }
  }
}
