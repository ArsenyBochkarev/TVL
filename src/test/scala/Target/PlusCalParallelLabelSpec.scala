package Target

import Translator.Frontend.TVIRReader
import Translator.Target.PlusCal
import org.scalatest.funsuite.AnyFunSuite

import java.nio.file.Files

class PlusCalParallelLabelSpec extends AnyFunSuite {
  test("branch labels use the active dispatcher and the branch PC of their own actor") {
    def actor(name: String): String =
      s"""Actor: $name
         |  1: IRParallelExec(1,1,(-1,0),List(2, 4),6)
         |  2: IRSkip(2,2,(1,1),3)
         |  3: IRParallelEnd(3,3,(1,1),6)
         |  4: IRSkip(4,4,(1,2),5)
         |  5: IRParallelEnd(5,5,(1,2),6)
         |  6: IREnd(6,6,(-1,-1))""".stripMargin

    val model = TVIRReader.fromTVIRString(
      actor("A") + "\n\n" + actor("B") + "\n\nLabels:\n  A.arm: 2\n  B.arm: 4\n")
    val dir = Files.createTempDirectory("tvl-parallel-label")
    try {
      val target = new PlusCal()
      target.setOutputFile(dir.resolve("Labels.tla").toString)
      target.setUserLabels(model.labels)
      val code = target.translate(model.ir)
      val formula = target.formatLTL("Positions", "F A.arm && F B.arm")
      for ((actor, branch, pc) <- List(("A", 1, 2), ("B", 2, 4))) {
        val dispatcher = s"TVLx_dispatch_1__${actor}"
        val variable = s"sched_block1__${actor}_branch${branch}"
        assert(code.contains(s"$dispatcher:"))
        assert(code.contains(s"await $variable = $pc;"))
        assert(formula.contains(raw"""(pc["$actor"] = "$dispatcher" /\ $variable = $pc)"""))
      }
    } finally {
      Files.deleteIfExists(dir.resolve("Labels.cfg"))
      Files.delete(dir)
    }
  }
}
