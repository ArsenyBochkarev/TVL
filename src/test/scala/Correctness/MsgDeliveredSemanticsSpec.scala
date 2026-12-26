package Correctness

import org.scalatest.funsuite.AnyFunSuite

class MsgDeliveredSemanticsSpec extends AnyFunSuite {
  private case class Scenario(name: String, actors: String, capacity: Int, holds: Boolean)

  private val scenarios = List(
    Scenario("two sends and one receive leave a copy undelivered",
      "actor Source { send 2 M to Sink } actor Sink { receive M from Source }", 2, false),
    Scenario("parallel sends and a branching receive deliver both copies",
      """actor Source { parallel { send M to Sink } and { send M to Sink } }
        |actor Sink {
        |  parallel { receive alts { M from Source => { skip } } } and { receive M from Source }
        |}""".stripMargin, 2, true),
    Scenario("every copy advances through a permanently nonempty queue",
      """actor Source {
        |  send 2 M to Sink
        |  repeat { send Ready to Gate; receive Ack from Sink; send M to Sink }
        |}
        |actor Gate { repeat { receive Ready from Source; send Go to Sink } }
        |actor Sink { repeat { receive Go from Gate; receive M from Source; send Ack to Source } }""".stripMargin,
      2, true),
    Scenario("activity on another channel cannot deliver a stranded copy",
      """actor Left { send M to Sink }
        |actor Right { repeat { send M to Sink; receive Ack from Sink } }
        |actor Sink { repeat { receive M from Right; send Ack to Right } }""".stripMargin, 2, false),
    Scenario("a ranged choice can wait for an empty channel even when another queue already holds the token",
      """actors [n in 1..2] N {}
        |instance Source of N[2] { send TOK to Sink; send Start to Gate }
        |actor Gate { receive Start from Source; send Ready to Sink }
        |actor Sink { receive Ready from Gate; choose [i in 1..2] { receive TOK from N[i] } }""".stripMargin, 1, false),
    Scenario("a client sends to a range of workers and receives both replies through a specialized collector",
      """actor Client {
        |  send Job to N[2..3]
        |  repeat 2 { receive alts { Done[j in 2..3] from Collector => { skip } } }
        |}
        |actors [i in 1..3] N { receive Job from Client; send Result[i] to Collector }
        |instance Collector of N[1] {
        |  repeat 2 { receive alts { Result[j] from N[j in 2..3] => { send Done[j] to Client } } }
        |}""".stripMargin, 1, true),
    Scenario("a blocked send creates no delivery obligation",
      "actor Source { send M to Sink } actor Sink { receive M from Source }", 0, true),
    Scenario("a receive-only channel creates no delivery obligation",
      "actor Source {} actor Sink { receive M from Source }", 1, true)
  )

  for (backend <- List("spin", "tla"); scenario <- scenarios) {
    test(s"$backend: ${scenario.name}") {
      val model = s"module Delivery\n${scenario.actors}\nspecs { MsgDeliveredProperty; }\n"
      ModelChecker.check(backend, "Delivery", model, scenario.capacity, scenario.holds)
    }
  }
}
