package Unit

import Translator.Frontend.{FrontendException, FrontendPipeline}
import org.antlr.v4.runtime.CharStreams
import org.scalatest.funsuite.AnyFunSuite

class ProceduralMacroSpec extends AnyFunSuite {
  // Keep source lines identical when comparing the entire IR with a manual expansion
  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(source.replace('\n', ' ')), debug = false)

  test("interleaved and repeated parameter types bind simultaneously and preserve expression precedence") {
    def model(body: String, definition: String = "") = compile(
      s"""module Swap
         |actor Left {} actor Right {}
         |actors [i in 1..2] N {
         |    expand [j in 3..4] { $body; send After[i+j] to Right }
         |}
         |$definition""".stripMargin)
    val actual = model("Swap(Pong, j, Right, Left, i+1, Ping)",
      """macro Swap(MSG: Ping, IDX: i, ACT: Left, ACT: Right, IDX: j, MSG: Pong) {
        |    receive Ping from Left
        |    repeat j { send Pong to Right }
        |    send Pair[10*i+2*j] to Left
        |}""".stripMargin)
    assert(actual == model("receive Pong from Right; repeat i+1 { send Ping to Left }; send Pair[10*j+2*(i+1)] to Right"))
  }

  test("local expand, choose and receive indices cannot capture caller arguments or change label indices") {
    def model(body: String, definition: String = "") = compile(
      s"""module Poll
         |actor Clock {} actors [n in 1..4] R {}
         |actor A {
         |    receive alts { Go[k in 0..1] from Clock => {
         |        choose [i in 2..3] { poll: $body }
         |    } }
         |}
         |$definition
         |specs { ltl P: "F A.poll[2][1]"; }""".stripMargin)
    val actual = model("Poll(R[i], Ack[i+k], i)",
      """macro Poll(ACT: peer, MSG: token, IDX: n) {
        |    expand [i in n..n+1] { send token to R[i] }
        |    choose [i in 0..1] { send T[i] to peer }
        |    receive alts { token from R[i in 1..2] => { send T[i] to peer } }
        |}""".stripMargin)
    assert(actual == model(
      """send Ack[i+k] to R[i]; send Ack[i+k] to R[i+1]
        |choose { send T[0] to R[i] } or { send T[1] to R[i] }
        |receive alts {
        |    Ack[i+k] from R[1] => { send T[1] to R[i] }
        |    Ack[i+k] from R[2] => { send T[2] to R[i] }
        |}""".stripMargin))
  }

  test("a standalone actor and a specialization can call a later definition under separate labels") {
    def model(client: String, head: String, definition: String = "") = compile(
      s"""module Requests
         |actor A { $client }
         |actors [n in 1..2] N {}
         |instance Head of N[1] { $head }
         |$definition
         |specs { ltl P: "F A.first"; ctl Q: "E[A.second U Head.start]"; }""".stripMargin)
    val actual = model("first: Ask(Head, Hi); second: Ask(N[2], Bye)", "start: Ask(A, Ready)",
      "macro Ask(ACT: peer, MSG: request) { send request to peer; receive Ack from peer }")
    assert(actual == model(
      "first: send Hi to N[1]; receive Ack from N[1]; second: send Bye to N[2]; receive Ack from N[2]",
      "start: send Ready to A; receive Ack from A"))
  }

  test("a cyclic family wraps its own actor arguments, literal addresses and computed addresses") {
    def ring(body: String, definition: String = "") =
      compile(s"module Ring $definition actors [i in 1..4 cyclic] R { $body }")
    val actual = ring("Relay(R[i-1], Token[i], i)",
      """macro Relay(ACT: source, MSG: token, IDX: pos) {
        |    receive token from source
        |    send token to R[pos+1]
        |    receive Ready from R[5]
        |}""".stripMargin)
    assert(actual == ring("receive Token[i] from R[(i+2)%4+1]; send Token[i] to R[i%4+1]; receive Ready from R[1]"))
  }

  test("an actor, a specialization and another cyclic family cannot wrap an out-of-bounds address") {
    val calls = List(
      "Read(R[5])" -> "macro Read(ACT: peer) { receive M from peer }",
      "Read(4)" -> "macro Read(IDX: pos) { receive M from R[pos+1] }",
      "Read()" -> "macro Read() { receive M from R[5] }")
    for (caller <- List("actor A", "instance A of R[1]", "actors [i in 1..2 cyclic] A"); (call, definition) <- calls) {
      val error = intercept[FrontendException] {
        compile(s"module Bounds $definition actors [i in 1..4 cyclic] R {} $caller { $call }")
      }
      assert(error.getMessage.contains("R[5] outside family bounds 1..4"), error.getMessage)
    }
  }

  test("macro, ACT, MSG and IDX remain available as ordinary names") {
    def model(body: String, definition: String = "") = compile(
      s"""module macro actor ACT { IDX: $body } actor macro { receive MSG from ACT }
         |$definition specs { ltl MSG: "F ACT.IDX"; }""".stripMargin)
    assert(model("Notify(MSG, macro)", "macro Notify(MSG: token, ACT: peer) { send token to peer }") ==
      model("send MSG to macro"))
  }
}
