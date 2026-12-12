package Unit

import Translator.Frontend.{FrontendPipeline, Mangling}
import Translator.IR.IRQueuePush
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class IndexedRangeSendSpec extends AnyFunSuite {
  test("ranged send substitutes family and receive indices in the message and both destination bounds") {
    val source =
      """module Fanout
        |actor Clock {}
        |actors [i in 1..2] S {
        |    receive alts {
        |        Go[j in 0..1] from Clock => {
        |            fanout: send Packet[2*i+j] to R[i+j..i+j+1]
        |        }
        |    }
        |}
        |actors [k in 1..4] R {}
        |""".stripMargin
    val model = FrontendPipeline.run(CharStreams.fromString(source), debug = false)
    for (i <- 1 to 2; j <- 0 to 1) {
      val sender = Mangling.actor("S", i)
      val instructions = model.ir(sender)
      val start = model.labels(sender)(Mangling.label("fanout", List(BigInt(j + 1))))
      val first = instructions(start).asInstanceOf[IRQueuePush]
      val second = instructions(first.next).asInstanceOf[IRQueuePush]
      val message = Mangling.message("Packet", 2 * i + j)
      val expected = (i + j to i + j + 1).map { k =>
        (message, s"Q[${Mangling.actor("R", k)}][$sender]")
      }
      assert(List(first, second).map(push => (push.msg, push.queueName)) == expected)
      assert(!instructions(second.next).isInstanceOf[IRQueuePush])
    }
  }
}
