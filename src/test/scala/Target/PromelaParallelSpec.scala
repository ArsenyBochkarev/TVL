package Target

import Translator.Frontend.TVIRReader
import Translator.Target.Promela
import org.scalatest.funsuite.AnyFunSuite

class PromelaParallelSpec extends AnyFunSuite {
  test("parallel labels remain actor-local when TVIR reuses the same instruction IDs") {
    def actor(name: String): String =
      s"""Actor: $name
         |  0: IRParallelExec(0,1,(-1,0),List(1, 2),6)
         |  1: IRChoice(1,2,(0,1),List(3, 4))
         |  2: IRParallelEnd(2,1,(0,2),6)
         |  3: IRParallelEnd(3,1,(0,1),6)
         |  4: IRParallelEnd(4,1,(0,1),6)
         |  6: IREnd(6,1,(-1,-1))
         |""".stripMargin
    val model = TVIRReader.fromTVIRString(actor("A") + "\n" + actor("B") + "\nLabels:\n  A.ready: 1\n  B.ready: 1\n")
    val target = new Promela()
    target.setUserLabels(model.labels)
    val code = target.translate(model.ir)
    val formula = target.formatLTL("Ready", "F (A.ready && B.ready)")
    for (name <- List("A", "B")) {
      val pc = s"sched_block0_branch1_TVLx_$name"
      assert(code.contains(s"int $pc = 1;"))
      assert(formula.contains(s"($name@TVLx_dispatch_0 && $pc == 1)"))
      for (end <- List(3, 4))
        assert(code.linesIterator.exists(line => line.contains(s"$pc == $end") && line.contains(s"TVL step L_$end -> L_6")))
    }
  }
}
