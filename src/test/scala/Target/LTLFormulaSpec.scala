package Target

import Translator.Target.{PlusCal, Promela}
import org.scalatest.funsuite.AnyFunSuite

import java.io.ByteArrayOutputStream

class LtlFormulaSpec extends AnyFunSuite {
  private val formula = "G(F.ready && !A.G -> F(G.ready || A.F))"

  test("Promela keeps F and G in remote references and translates standalone operators") {
    val target = new Promela()
    assert(target.formatLTL("Ready", formula) == "ltl Ready { [](F@ready && !A@G -> <>(G@ready || A@F)) }")
  }

  test("PlusCal resolves F and G as names in references and operators elsewhere") {
    val target = new PlusCal()
    target.setUserLabels(Map("F" -> Map("ready" -> 1), "G" -> Map("ready" -> 2), "A" -> Map("F" -> 3, "G" -> 4)))
    assert(target.formatLTL("Ready", formula) ==
      """Ready == []((pc["F"] = "L_1") /\ ~(pc["A"] = "L_4") => <>((pc["G"] = "L_2") \/ (pc["A"] = "L_3")))""")
  }

  test("PlusCal only warns about unsupported U and W when they are operators") {
    val target = new PlusCal()
    target.setUserLabels(Map("U" -> Map("W" -> 1), "W" -> Map("U" -> 2)))
    for (op <- List("U", "W")) {
      val output = new ByteArrayOutputStream()
      Console.withOut(output) {
        target.formatLTL("Names", "U.W && W.U")
        assert(output.size() == 0)
        target.formatLTL("Until", s"U.W $op W.U")
        assert(output.toString.contains(s"Unsupported LTL operator '$op'"))
      }
    }
  }
}
