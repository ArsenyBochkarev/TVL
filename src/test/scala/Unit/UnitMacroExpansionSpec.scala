package Unit

import Grammar.{TVLLexer, TVLParser}
import Translator.Frontend.{Mangling, MacroExpansion, FrontendException, FrontendPipeline, TVIRReader}
import Translator.IR.{IRBranch, IRQueuePop, IRQueuePush, IRSkip}
import Translator.Target.PlusCal
import org.antlr.v4.runtime.{CharStreams, CommonTokenStream}
import org.antlr.v4.runtime.tree.{TerminalNode, Trees}
import org.scalatest.funsuite.AnyFunSuite

import java.nio.file.Files
import scala.jdk.CollectionConverters.*

class UnitMacroExpansionSpec extends AnyFunSuite {
  private def parse(source: String): (TVLParser.ProgramContext, CommonTokenStream) = {
    val tokens = new CommonTokenStream(new TVLLexer(CharStreams.fromString(source)))
    (FrontendPipeline.parse(tokens), tokens)
  }

  private def assertExpansion(source: String, expected: String): TVLParser.ProgramContext = {
    val (tree, tokens) = parse(source)
    val expanded = MacroExpansion.expand(tree, tokens)
    val (ordinary, _) = parse(expected)
    // Statement terminators are optional in TVL. The two trees must otherwise
    // spell the same sequence of concrete declarations, labels and statements
    assert(expanded.getText.replace(";", "") == ordinary.getText.replace(";", ""))
    expanded
  }

  private def compile(source: String) =
    FrontendPipeline.run(CharStreams.fromString(source), debug = false)

  private def actor(base: String, i: Int) = Mangling.actor(base, BigInt(i))
  private def msg(base: String, i: Int) = Mangling.message(base, BigInt(i))
  private def label(base: String, indices: Int*) = Mangling.label(base, indices.toList.map(i => BigInt(i)))

  test("actor introduces a single actor and actors requires a family range") {
    val invalidDeclarations = Seq(
      "actor [i in 1..2] A {}",
      "actor [i in 1..2 cyclic] A {}",
      "actors cyclic [i in 1..2] A {}",
      "actors [i in 1..2, cyclic] A {}",
      "actors A {}",
      "actors cyclic A {}"
    )
    invalidDeclarations.foreach { declaration =>
      withClue(declaration) {
        intercept[FrontendException] { parse(s"module Invalid $declaration") }
      }
    }
  }

  test("a cyclic family and a specialized member expand to ordinary actors with shared token names") {
    val r1 = actor("R", 1)
    val r2 = actor("R", 2)
    val t1 = msg("T", 1)
    val t2 = msg("T", 2)
    assertExpansion(
      """module Ring
        |actor Monitor interacts with Head, R[2] {
        |    receive 2 T[1] from Head
        |    send T[2] to R[2]
        |}
        |actors [i in 1..1+1 cyclic] R {
        |    send T[i] to R[i+5]
        |    receive alts { T[1] from R[i-5] => { send T[1] to Monitor } }
        |}
        |instance Head of R[1] { sent: send 2 T[1] to Monitor }
        |""".stripMargin,
      s"""module Ring
         |actor Monitor interacts with $r1, $r2 {
         |    receive $t1 from $r1
         |    receive $t1 from $r1
         |    send $t2 to $r2
         |}
         |actor $r1 { sent: send $t1 to Monitor; send $t1 to Monitor }
         |actor $r2 {
         |    send $t2 to $r1
         |    receive alts { $t1 from $r1 => { send $t1 to Monitor } }
         |}
         |""".stripMargin)
  }

  test("counted sends and receives expand to ordinary statements with their original labels and source lines") {
    val source =
      """module Counts
        |actor A {
        |    tx: send 3 M to B;
        |    rx: receive 2 M from B;
        |    send 1 N to B;
        |    receive 1 N from B;
        |    noSend: send 0 N to B;
        |    noReceive: receive 0 N from B;
        |} actor B {}""".stripMargin
    val expanded = assertExpansion(source,
      """module Counts actor A {
        |    tx: send M to B; send M to B; send M to B
        |    rx: receive M from B; receive M from B
        |    send N to B; receive N from B
        |    noSend: skip; noReceive: skip
        |} actor B {}""".stripMargin)
    val items = expanded.module_def().actor_def(0).block().block_item().asScala
    assert(items.map(_.statement().getStart.getLine).toList == List(3, 3, 3, 4, 4, 5, 6, 7, 8))
  }

  test("an oversized message count is reported at its source position") {
    val source = "module Counts actor A {\n    receive 2147483648 M from A\n}"
    val (tree, tokens) = parse(source)
    val error = intercept[FrontendException](MacroExpansion.expand(tree, tokens))
    assert(error.getMessage.contains("line 2:13: message count exceeds 2147483647"), error.getMessage)
  }

  test("procedural macros disappear before IR generation, preserving call labels and definition lines") {
    val expanded = assertExpansion(
      """module Calls
        |import Other
        |actor A { first: Ask(B, Ping) second: Ask(B, Pong) }
        |macro Ask(ACT: peer, MSG: request) {
        |    send request to peer
        |    receive Ack from peer
        |}
        |actor B {}
        |specs { ltl P: "F A.second"; }""".stripMargin,
      """module Calls
        |import Other
        |actor A {
        |    first: send Ping to B; receive Ack from B
        |    second: send Pong to B; receive Ack from B
        |}
        |actor B {}
        |specs { ltl P: "F A.second"; }""".stripMargin)
    val items = expanded.module_def().actor_def(0).block().block_item().asScala
    assert(items.map(_.statement().getStart.getLine).toList == List(5, 6, 5, 6))
  }

  test("expand splices consecutive commands into a Core-TVL repeat and remains usable as a name") {
    assertExpansion(
      """module expand actor A {
        |    repeat 3 {
        |        expand: expand [expand in 5..6] {
        |            sent: send expand[expand] to B
        |            receive Ack from B
        |        }
        |    }
        |} actor B {}""".stripMargin,
      s"""module expand actor A {
         |    repeat 3 {
         |        expand: ${label("sent", 1)}: send ${msg("expand", 5)} to B
         |        receive Ack from B
         |        ${label("sent", 2)}: send ${msg("expand", 6)} to B
         |        receive Ack from B
         |    }
         |} actor B {}""".stripMargin)
  }

  test("choice ranges expand to one ordinary Core-TVL choose before IR generation") {
    assertExpansion(
      """module Pick actor A {
        |    pick: choose [i in 1..2] { loop: repeat i { skip } }
        |          or [i in 3..2] { skip }
        |          or { cancel: skip }
        |}""".stripMargin,
      s"""module Pick actor A {
        |    pick: choose { ${label("loop", 1)}: repeat 1 { skip } }
        |          or { ${label("loop", 2)}: repeat 2 { skip } }
        |          or { cancel: skip }
        |}""".stripMargin)
  }

  test("empty destination ranges produce one skip and zero-count sends produce one skip per destination") {
    val receivers = (1 to 3).map(i => s"actor ${actor("R", i)} {}").mkString(" ")
    assertExpansion(
      """module Counts
        |actors [i in 1..1] S {
        |    one: send 0 M to R[1]
        |    many: send 0 M to R[1..3]
        |    counted: send 3 M to R[2..1]
        |    empty: send 0 M to R[2..1]
        |}
        |actors [j in 1..3] R {}
        |""".stripMargin,
      s"module Counts actor ${actor("S", 1)} { one: skip; many: skip; skip; skip; counted: skip; empty: skip } $receivers")
  }

  test("specialization suppresses an out-of-range reference in the replaced body") {
    val r1 = actor("R", 1)
    val r2 = actor("R", 2)
    assertExpansion(
      """module Line
        |actors [i in 1..2] R { send Next to R[i+1] }
        |instance Tail of R[2] { receive Next from R[1] }
        |""".stripMargin,
      s"module Line actor $r1 { send Next to $r2 } actor $r2 { receive Next from $r1 }")
  }

  test("integer indices support signed operands, precedence, truncation and grouping") {
    val explicit = (0 to 2).map { i =>
      val next = (i + 1) % 3
      s"actor ${actor("A", i)} { send ${msg("T", i * 2 + 1)} to ${actor("A", next)} }"
    }
    assertExpansion(
      """module Math
        |actors [i in 0..+2 cyclic] A {
        |    send T[-(7 / 3) + (-7 % 3) + (i+2) * 2] to A[(i+2)-1]
        |}""".stripMargin,
      "module Math " + explicit.mkString(" "))
  }

  test("negative bounds are rejected in all actor and message ranges, including empty ranges") {
    val cases = Seq(
      "actors [i in -1..1%s] A {}",
      "actors [i in 0..1-2%s] A {}",
      "actors [i in 0..1%s] A { send M to A[0..i-1] }",
      "actors [i in 0..1%s] A { receive alts { M from A[j in -1..0] => {} } }",
      "actors [i in 0..1%s] A { receive alts { M from A[j in 0..i-1] => {} N from A[i] => {} } }",
      "actors [i in 0..1%s] A { receive alts { M[j in -1..0] from A[i] => {} } }",
      "actors [i in 0..1%s] A { receive alts { M[j in 0..i-1] from A[i] => {} N from A[i] => {} } }")
    for (family <- cases; modifier <- List("", " cyclic")) {
      val declaration = family.format(modifier)
      withClue(declaration) {
        val error = intercept[FrontendException](compile("module Bounds " + declaration))
        assert(error.getMessage.contains("requires nonnegative bounds"), error.getMessage)
      }
    }
  }

  test("an actor range uses the addressed family's bounds") {
    val a = actor("A", 0)
    val left = actor("R", 1)
    val right = actor("R", 2)
    assertExpansion(
      """module CrossFamily
        |actors [i in 0..0] A { send M to R[1..2] }
        |actors [i in 1..2 cyclic] R {}
        |""".stripMargin,
      s"module CrossFamily actor $a { send M to $left; send M to $right } actor $left {} actor $right {}")
  }

  test("negative message indices fail after substitution in sends, receives and receive alternatives") {
    val statements = Seq(
      "send Token[-1] to B[0]",
      "send 0 Token[i-1] to B[1..0]",
      "receive Token[i-1] from B[0]",
      "receive alts { Token[j-1] from B[j in 0..1] => {} }")
    for (statement <- statements) {
      val error = intercept[FrontendException] {
        compile(s"module Indices actors [i in 0..1 cyclic] A { $statement } actors [k in 0..1] B {}")
      }
      assert(error.getMessage.contains("message Token[-1] requires a nonnegative index"), error.getMessage)
      assert(error.getMessage.contains("in actor A[0]"), error.getMessage)
    }
  }

  test("zero is a valid message index in both send and receive") {
    val model = compile("module Messages actor A { send Token[1-1] to B } actor B { receive Token[0] from A }")
    assert(model.ir("A").values.collect { case push: IRQueuePush => push.msg }.toList == List(msg("Token", 0)))
    assert(model.ir("B").values.collect { case pop: IRQueuePop => pop.msg }.toList == List(msg("Token", 0)))
  }

  test("an external cyclic actor index in a formula reports the address and declared bounds") {
    val error = intercept[FrontendException] {
      compile("""module Ring actors [i in 1..4 cyclic] R {} specs { ltl P: "F R[-1].ACTOR_END"; }""")
    }
    assert(error.getMessage.contains("R[-1] outside family bounds 1..4"), error.getMessage)
  }

  test("repeat accepts zero and rejects a negative count") {
    compile("module Counts actor A { repeat 0 { skip } }")
    intercept[FrontendException](compile("module Counts actor A { repeat -1 { skip } }"))
  }

  test("send ranges expand in numeric order and alternative ranges form one receive with scoped labels") {
    val a = actor("A", 2)
    val r3 = actor("R", 3)
    val r4 = actor("R", 4)
    val t1 = msg("T", 1)
    val t2 = msg("T", 2)
    val u3 = msg("U", 3)
    val u4 = msg("U", 4)
    assertExpansion(
      """module Ranges
        |actors [i in 2..2] A {
        |    first: send 2 T[i] to R[3..4]
        |    receive alts {
        |        T[j in 1..2] from R[k in 3..4] => { seen: send T[j] to R[k] }
        |        U[j] from R[j in 3..4] => { skip }
        |        V[j in 3..4] from R[j] => { skip }
        |        Empty from R[j in 5..4] => { skip }
        |        otherwise => { skip }
        |    }
        |}
        |actors [k in 3..4] R {}
        |""".stripMargin,
      s"""module Ranges
         |actor $a {
         |    first: send $t2 to $r3
         |    send $t2 to $r3
         |    send $t2 to $r4
         |    send $t2 to $r4
         |    receive alts {
         |        $t1 from $r3 => { ${label("seen", 1)}: send $t1 to $r3 }
         |        $t1 from $r4 => { ${label("seen", 2)}: send $t1 to $r4 }
         |        $t2 from $r3 => { ${label("seen", 3)}: send $t2 to $r3 }
         |        $t2 from $r4 => { ${label("seen", 4)}: send $t2 to $r4 }
         |        $u3 from $r3 => { skip }
         |        $u4 from $r4 => { skip }
         |        ${msg("V", 3)} from $r3 => { skip }
         |        ${msg("V", 4)} from $r4 => { skip }
         |        otherwise => { skip }
         |    }
         |}
         |actor $r3 {}
         |actor $r4 {}
         |""".stripMargin)
  }

  test("ranges in ordinary actors and specializations preserve the IR, labels and formulas of explicit transfers") {
    for ((decl, sender) <- List("actor Sender" -> "Sender", "instance Sender of N[1]" -> actor("N", 1))) {
      def model(sends: String, echoes: String, done: String) = compile(
        s"""module Fanout
           |actors [i in 1..3 cyclic] N {}
           |$decl {
           |    first: $sends
           |    receive alts {
           |        $echoes
           |        $done => { seen: skip }
           |    }
           |}
           |specs { ltl P: "F Sender.seen[4]"; }
           |""".stripMargin)
      val ranged = model(
        "send Init to N[2..3]; empty: send Init to N[3..2]",
        "Gone from N[k in 3..2] => {} Echo from N[i in 2..3] => { send Ack[i] to N[i] }",
        "Done[j in 4..5] from N[2]")
      val explicit = model(
        "send Init to N[2]; send Init to N[3]; empty: skip",
        "Echo from N[2] => { send Ack[2] to N[2] } Echo from N[3] => { send Ack[3] to N[3] }",
        "Done[4] from N[2] => Done[5] from N[2]")
      assert(ranged == explicit)
      assert(ranged.userSpecs.exists(_.formula == s"F $sender.${label("seen", 4)}"))
    }
  }

  test("ranges in ordinary actors and specializations use local indices and strict family bounds") {
    val cases = List(
      "send M to N[i..3]" -> "unbound index 'i'",
      "receive alts { M from N[j in 2..3] => {} } send M to N[j..3]" -> "unbound index 'j'",
      "send M to N[0..-1]" -> "requires nonnegative bounds",
      "send M to N[2..4]" -> "N[4] outside family bounds 1..3",
      "receive alts { M from N[j in 0..1] => {} }" -> "N[0] outside family bounds 1..3",
      "receive alts { M[j in 4..5] from N[j] => {} }" -> "N[4] outside family bounds 1..3",
      "receive alts { M[j in 2..1] from N[2] => {} otherwise => {} }" -> "at least one ordinary alternative")
    for (decl <- List("actor A", "instance A of N[1]"); (body, reason) <- cases) {
      val error = intercept[FrontendException] {
        compile(s"module Bounds actors [i in 1..3 cyclic] N {} $decl { $body }")
      }
      assert(error.getMessage.contains(reason), error.getMessage)
    }
  }

  test("grouped headers generate the same IR as explicit branches in ordinary and specialized actors") {
    val grouped = """X from Peer => Y from Peer => { send 2 Ack to Peer; break }
                    |X from Peer => Z from Peer => { break }
                    |Done from Peer => { skip }
                    |otherwise => { skip }""".stripMargin
    val explicit = """X from Peer => { send Ack to Peer; send Ack to Peer; break } Y from Peer => { send Ack to Peer; send Ack to Peer; break }
                     |X from Peer => { break } Z from Peer => { break }
                     |Done from Peer => { skip }
                     |otherwise => { skip }""".stripMargin

    for (actorDecl <- List("actor A", "actors [i in 1..1] R {} instance A of R[1]")) {
      def source(branches: String) = s"module Group actor Peer {} $actorDecl { repeat { receive alts { $branches } } }"
      assert(compile(source(grouped)).ir == compile(source(explicit)).ir)
    }
  }

  test("branch numbers continue across headers and groups and skip empty ranges") {
    val receiver = actor("R", 1)
    val source =
      """module Groups
        |actors [i in 1..1] R {
        |    receive alts {
        |        Gone[j in 3..2] from R[i] =>
        |        M[j in 4..5] from R[k in 1..1] =>
        |        N[j in 4..4] from R[i] => { seen: send Ack[j] to Peer }
        |        S[h in 7..7] from R[i] => { solo: skip }
        |    }
        |} actor Peer {}""".stripMargin
    assertExpansion(source,
      s"""module Groups
         |actor $receiver {
         |    receive alts {
         |        ${msg("M", 4)} from $receiver => { ${label("seen", 1)}: send ${msg("Ack", 4)} to Peer }
         |        ${msg("M", 5)} from $receiver => { ${label("seen", 2)}: send ${msg("Ack", 5)} to Peer }
         |        ${msg("N", 4)} from $receiver => { ${label("seen", 3)}: send ${msg("Ack", 4)} to Peer }
         |        ${msg("S", 7)} from $receiver => { ${label("solo", 4)}: skip }
         |    }
         |} actor Peer {}""".stripMargin)
  }

  test("nested groups in a standalone actor preserve source lines and resolve LTL and CTL label references") {
    val source =
      """module Nested
        |actor A {
        |    wait: receive alts {
        |        X from Peer =>
        |        Y from Peer => {
        |            receive alts {
        |                P from Peer => Q from Peer => { seen: send Ack to Peer }
        |            }
        |        }
        |    }
        |}
        |actor Peer {}
        |specs {
        |    ltl First: "F A.seen[1][2]";
        |    ctl Last: "E[A.wait U A.seen[2][1]]";
        |}""".stripMargin
    val (tree, tokens) = parse(source)
    val expanded = MacroExpansion.expand(tree, tokens)
    val fromTokens = Trees.findAllTokenNodes(expanded, TVLParser.FROM).asScala
    assert(fromTokens.map(_.asInstanceOf[TerminalNode].getSymbol.getLine).toList == List(4, 7, 7, 5, 7, 7))
    val result = compile(source)
    val labels = result.labels("A")
    val copies = for (outer <- 1 to 2; inner <- 1 to 2) yield labels(label("seen", outer, inner))
    assert(copies.distinct.size == 4)
    assert(copies.forall(pc => result.ir("A")(pc).asInstanceOf[IRQueuePush].lineNumber == 7))
    assert(result.ir("A")(labels("wait")).isInstanceOf[IRBranch])
    val formulas = result.userSpecs.map(s => s.name -> s.formula).toMap
    assert(formulas("First") == s"F A.${label("seen", 1, 2)}")
    assert(formulas("Last") == s"E[A.wait U A.${label("seen", 2, 1)}]")
    val missing = intercept[FrontendException](compile(source.replace("F A.seen[1][2]", "F A.seen")))
    assert(missing.getMessage.contains("A.seen requires indices"))
  }

  test("nested ranged receive labels identify the incoming message and sender by branch position") {
    val model = compile(
      """module Nested
        |actor P {}
        |actors [n in 3..4] S {}
        |actors [i in 2..2] R {
        |    start: receive alts {
        |        Start[j in 5..6] from P => {
        |            wait: receive alts {
        |                Stop from P =>
        |                Ack[k in 7..8] from S[m in 3..4] => { seen: skip }
        |            }
        |        }
        |    }
        |}
        |specs { ltl P3: "F R[2].seen[2][3]"; }
        |""".stripMargin)
    val receiver = actor("R", 2)
    val labels = model.labels(receiver)
    val ir = model.ir(receiver)
    val outer = ir(labels("start")).asInstanceOf[IRBranch]
    assert(outer.cases.map(_.msg) == List(msg("Start", 5), msg("Start", 6)))
    val expected = List(
      ("Stop", "P"),
      (msg("Ack", 7), actor("S", 3)), (msg("Ack", 7), actor("S", 4)),
      (msg("Ack", 8), actor("S", 3)), (msg("Ack", 8), actor("S", 4)))
    for ((start, i) <- outer.cases.zipWithIndex) {
      assert(start.bodyStart == labels(label("wait", i + 1)))
      val inner = ir(start.bodyStart).asInstanceOf[IRBranch]
      assert(inner.cases.map(c => (c.msg, c.queueName)) == expected.map((m, s) => (m, s"Q[$receiver][$s]")))
      val expectedBodies = (1 to 5).map(n => labels(label("seen", i + 1, n)))
      assert(inner.cases.map(_.bodyStart) == expectedBodies)
      assert(expectedBodies.forall(id => ir(id).isInstanceOf[IRSkip]))
    }
    assert(model.userSpecs.exists(_.formula == s"F $receiver.${label("seen", 2, 3)}"))
  }

  test("ordinary and otherwise blocks inherit the path and an ordinary branch counts toward later positions") {
    val model = compile(
      """module Paths actor P {}
        |actors [i in 2..2] R {
        |    receive alts {
        |        Stop from P => { plain: skip }
        |        Start[j in 5..5] from P => {
        |            wait: receive alts {
        |                Ack from P => { ack: skip }
        |                otherwise => { fallback: skip }
        |            }
        |        }
        |        otherwise => { idle: skip }
        |    }
        |}""".stripMargin)
    val names = model.labels(actor("R", 2)).keySet.map(Mangling.display)
    assert(names == Set("plain", "wait[2]", "ack[2]", "fallback[2]", "idle"))
  }

  test("the shared body sees only the indices bound for its own header") {
    val source = """module Bindings actors [i in 1..1] A {
                   |    receive alts {
                   |        X[j in 1..2] from A[i] =>
                   |        Y[k in 3..4] from A[i] => { send Ack[j] to Peer }
                   |    }
                   |} actor Peer {}""".stripMargin
    assert(compile(source.replace("send Ack[j] to Peer", "skip")).ir.contains(actor("A", 1)))
    val error = intercept[FrontendException](compile(source))
    assert(error.getMessage.contains("unbound index 'j'"), error.getMessage)
  }

  test("a nested binder cannot shadow the binder of an empty sibling header") {
    val source = """module Scopes actors [i in 1..1] A {
                   |    receive alts {
                   |        M[k in 1..1] from A[i] =>
                   |        N[j in 2..1] from A[i] => {
                   |            receive alts { T[j in 1..1] from A[i] => { skip } }
                   |        }
                   |    }
                   |}""".stripMargin
    val error = intercept[FrontendException](compile(source))
    assert(error.getMessage.contains("index 'j' is already bound"), error.getMessage)
  }

  test("separate groups may use the same label at different branch positions") {
    val result = compile(
      """module Groups actor A {
        |    receive alts {
        |        M from A => N from A => { seen: skip }
        |        P from A => Q from A => { seen: skip }
        |    }
        |}""".stripMargin)
    assert(result.labels("A").keySet == (1 to 4).map(n => label("seen", n)).toSet)
  }

  test("a ranged send labels its first send or its skip when the range is empty") {
    val source =
      """module Fanout
        |actors [i in 1..2] A {
        |    first: send M to A[3-i..i-1]
        |    done: ready: receive M from A[2]
        |    last: send M to A[2..1]
        |}
        |""".stripMargin
    val a1 = actor("A", 1)
    val a2 = actor("A", 2)
    assertExpansion(source,
      s"""module Fanout
         |actor $a1 { first: skip; done: ready: receive M from $a2; last: skip }
         |actor $a2 { first: send M to $a1; done: ready: receive M from $a2; last: skip }
         |""".stripMargin)

    val result = compile(source + """specs { ltl P: "F A[1].first"; }""")
    assert(result.userSpecs.exists(_.formula == s"F $a1.first"))
    val first = result.ir(a1)(result.labels(a1)("first")).asInstanceOf[IRSkip]
    assert(first.next == result.labels(a1)("done"))
    assert(result.ir(a1)(result.labels(a1)("last")).isInstanceOf[IRSkip])
    val sent = result.ir(a2)(result.labels(a2)("first")).asInstanceOf[IRQueuePush]
    assert(sent.queueName == s"Q[$a1][$a2]")
    assert(result.labels(a2)("done") == result.labels(a2)("ready"))
    assert(result.ir(a2)(result.labels(a2)("ready")).isInstanceOf[IRQueuePop])
  }

  test("ordinary pipeline retains selected source lines, nested branch labels, formulas and TVIR round-trip") {
    val source =
      """module Labels
        |actors [i in 1..2] A {
        |    repeat {
        |        receive alts {
        |            T[j in 1..2] from Head => {
        |                receive alts {
        |                    U[k] from A[k in 1..2] => { seen: send T[j] to Head }
        |                }
        |            }
        |        }
        |    }
        |}
        |instance Head of A[1] {
        |    start: receive U[1] from A[2]
        |}
        |specs {
        |    ltl Delivery: "[] (Head.start -> <> A[2].seen[1][2])";
        |    ctl Finish: "EF A[1].ACTOR_END";
        |}""".stripMargin
    val result = compile(source)
    val head = actor("A", 1)
    val a2 = actor("A", 2)
    assert(result.ir.keySet == Set(head, a2))
    val sends = result.ir(a2).values.collect { case push: IRQueuePush => push }.toList
    assert(sends.size == 4 && sends.forall(_.lineNumber == 7))
    assert(result.ir(head).values.collect { case pop: IRQueuePop => pop.lineNumber }.toList == List(14))
    val seen = label("seen", 1, 2)
    assert(result.ir(a2)(result.labels(a2)(seen)).asInstanceOf[IRQueuePush].msg == msg("T", 1))
    val formulas = result.userSpecs.map(s => s.name -> s.formula).toMap
    assert(formulas("Delivery").contains(s"$head.start") && formulas("Delivery").contains(s"$a2.$seen"))
    assert(formulas("Finish").contains(s"$head.ACTOR_END"))
    assert(TVIRReader.fromTVIRString(result.toTVIRString).toTVIRString == result.toTVIRString)
  }

  test("generated actors and tokens stay distinct from literal identifiers that resemble their encodings") {
    val a1 = actor("A", 1)
    val t1 = msg("T", 1)
    val result = compile(s"""module Collision
                           |actor $a1 { send $t1 to A[1] }
                           |actors [i in 1..1] A { send T[i] to $a1 }
                           |""".stripMargin)
    val ordinary = Mangling.literal(a1)
    assert(result.ir.keySet == Set(a1, ordinary) && ordinary != a1)
    def pushedBy(name: String) = result.ir(name).values.collectFirst { case p: IRQueuePush => p }.get
    assert(pushedBy(ordinary).msg == Mangling.literal(t1))
    assert(pushedBy(a1).msg == t1 && pushedBy(ordinary).msg != t1)
    assert(pushedBy(ordinary).queueName != pushedBy(a1).queueName)
  }

  test("CTL until preserves its brackets and resolves constant arithmetic against the specialized body") {
    val result = compile(
      """module Until
        |actors [i in 0..1 cyclic] A {
        |    wait: receive alts { T[j in 2..3] from Head => { seen: skip } }
        |}
        |instance Head of A[0] { ready: skip }
        |specs { ctl P: "E[A[1 - 1].ready U A[3 / 2].seen[(1+3)/2]]"; }
        |""".stripMargin)
    val receiver = actor("A", 1)
    val seen = label("seen", 2)
    val labels = result.labels(receiver)
    val wait = result.ir(receiver)(labels("wait")).asInstanceOf[IRBranch]
    assert(wait.cases.exists(c => c.msg == msg("T", 3) && c.bodyStart == labels(seen)))
    val expected = s"E[${actor("A", 0)}.ready U $receiver.$seen]"
    assert(result.userSpecs.exists(s => s.logic == "ctl" && s.name == "P" && s.formula == expected))
  }

  test("a reserved label in a ranged receive is rejected at its declaration") {
    val source =
      """module Recovery
        |actors [i in 1..1] A {
        |    start_retry: receive alts { T[j in 2..3] from A[i] => { fail_recv: skip } }
        |}
        |specs { RecoveryProperty; }
        |""".stripMargin
    val error = intercept[FrontendException](compile(source)).getMessage
    assert(error.contains("line 3:61: ambiguous reserved label 'fail_recv' in a copied block"), error)
    assert(error.contains("in actor A[1]"), error)
  }

  test("recovery labels on a ranged receive and in its otherwise block keep their original names") {
    val result = compile(
      """module Recovery
        |actors [i in 1..1] A {
        |    start_retry: receive alts {
        |        T[j in 2..3] from A[i] => { received: skip }
        |        otherwise => { fail_recv: skip }
        |    }
        |}
        |specs { RecoveryProperty; }
        |""".stripMargin)
    val a = actor("A", 1)
    assert(result.ir(a)(result.labels(a)("start_retry")).isInstanceOf[IRBranch])
    assert(result.labels(a).keySet == Set("start_retry", "fail_recv", label("received", 1), label("received", 2)))
    assert(result.userSpecs.map(_.formula) == List(s"[] ($a.fail_recv -> <> $a.start_retry)"))
  }

  test("a failing receive alternative retains its message index, expression and macro call site") {
    val source =
      """module IndexError
        |actor B {}
        |macro P() {
        |    receive alts {
        |        M[j in 1..3] from B => { send T[2/(2-j)] to B }
        |    }
        |}
        |actor A { P() }""".stripMargin
    val error = intercept[FrontendException](compile(source)).getMessage
    assert(error.contains("line 5:42: division or remainder by zero"), error)
    assert(error.contains("j=2"), error)
    assert(error.contains("macro 'P' called at line 8:11"), error)
    assert(error.contains("in actor A"), error)
  }

  test("a failing receive alternative retains both local indices alongside macro and caller indices") {
    val source =
      """module IndexError
        |actors [i in 4..5] B {}
        |macro P(IDX: n) {
        |    receive alts {
        |        M[j in 2..3] from B[k in 4..5] => { send T[1/(n-j-k)] to B[k] }
        |    }
        |}
        |actors [i in 8..8] A { P(i) }""".stripMargin
    val error = intercept[FrontendException](compile(source)).getMessage
    for (part <- List("division or remainder by zero", "j=3", "k=5", "caller i=8", "local n=8", "in actor A[8]"))
      assert(error.contains(part), error)
  }

  test("PlusCal declares receive-only tokens and encloses one surviving case with otherwise in either") {
    val result = compile(
      """module Remaining
        |actors [i in 1..1] A {
        |    receive alts {
        |        Gone[j in 2..1] from Source => { skip }
        |        T[j in i..i] from Source => { skip }
        |        otherwise => { skip }
        |    }
        |}
        |actor Source {}
        |""".stripMargin)
    val dir = Files.createTempDirectory("tvl-family-pluscal")
    try {
      val target = new PlusCal()
      target.setOutputFile(dir.resolve("Remaining.tla").toString)
      val code = target.translate(result.ir)
      val token = msg("T", 1)
      val channel = Mangling.channel(actor("A", 1), "Source")
      val queue = s"""channels["$channel"]"""
      assert(code.contains(s"$channel |-> <<>>"))
      assert(code.contains(s"""Head($queue) = "MSG_$token""""))
      assert(code.contains(s"$queue := Tail($queue)"))
      val alternatives = code.linesIterator.map(_.trim).filter(Set("either", "or", "end either;")).toList
      assert(alternatives == List("either", "or", "end either;"))
    } finally {
      Files.deleteIfExists(dir.resolve("Remaining.cfg"))
      Files.deleteIfExists(dir)
    }
  }

  test("existing names can still use contextual keywords in ordinary programs") {
    val result = compile(
      """module in
        |actor cyclic { of: send in to instance }
        |actor instance { receive in from cyclic }
        |actor actors { actors: send actors to cyclic }
        |specs { ltl of: "F cyclic.of"; }
        |""".stripMargin)
    assert(result.ir.keySet == Set("cyclic", "instance", "actors"))
    assert(result.labels("cyclic").contains("of"))
    assert(result.labels("actors").contains("actors"))
    assert(result.userSpecs.exists(s => s.name == "of" && s.formula == "F cyclic.of"))
    assert(result.ir("cyclic").values.exists {
      case p: IRQueuePush => p.msg == "in" && p.queueName == "Q[instance][cyclic]"
      case _ => false
    })
  }

  test("duplicate label declarations report their full name within the concrete actor") {
    val cases = Seq(
      "actor A { here: skip here: skip }" -> "A.here",
      "actor A { here: here: skip }" -> "A.here",
      "actor A { choose { here: skip } or { here: skip } }" -> "A.here",
      "actors [i in 1..1] A { here: send M to A[2..1] here: skip }" -> "A[1].here",
      "actors [i in 1..2] A {} instance H of A[2] { here: skip here: skip }" -> "A[2].here",
      """actors [i in 1..2] A { receive alts {
        |    T[j in 1..2] from A[i] => { seen: skip }
        |} receive alts {
        |    U[j in 2..3] from A[i] => { seen: skip }
        |} }""".stripMargin -> "A[1].seen[1]"
    )
    cases.foreach { (declaration, qualifiedLabel) =>
      withClue(declaration) {
        val error = intercept[FrontendException](compile("module Labels " + declaration))
        assert(error.getMessage.contains(s"ambiguous label $qualifiedLabel"), error.getMessage)
      }
    }
  }

  test("distinct label indices and different actors can reuse a label name") {
    val result = compile(
      """module Labels
        |actor B { here: skip }
        |actors [i in 1..2] A {
        |    here: receive alts { M[j in 1..2] from B => { here: skip } }
        |}
        |""".stripMargin)
    assert(result.labels("B").keySet == Set("here"))
    for (i <- 1 to 2) {
      assert(result.labels(actor("A", i)).keySet == Set("here", label("here", 1), label("here", 2)))
    }
  }

  test("ACTOR_END is reserved even in a receive branch with no surviving copies") {
    val declarations = Seq(
      "actor A { ACTOR_END: skip }",
      "actors [i in 0..1] A { receive alts { M[j in 1..0] from A[i] => { ACTOR_END: skip } N from A[i] => {} } }")
    declarations.foreach { declaration =>
      val error = intercept[FrontendException](compile("module Labels " + declaration))
      assert(error.getMessage.contains("ACTOR_END is reserved"), error.getMessage)
    }
  }

  test("receive alts rejects a nested parallel only when its branch survives expansion") {
    def model(branch: String) = compile(
      s"""module Nesting
         |actors [i in 0..1] A {
         |    parallel {
         |        receive alts {
         |            $branch
         |            N from A[i] => { skip }
         |        }
         |    } and { skip }
         |}""".stripMargin)
    def branch(range: String) = s"M[j in $range] from A[i] => { parallel { skip } and { skip } }"
    assert(model(branch("1..0")) == model(""))
    val error = intercept[FrontendException](model(branch("1..1")))
    assert(error.getMessage.contains("nested parallel"), error.getMessage)
  }

  test("index error identifies the concrete actor and the invalid address") {
    val error = intercept[FrontendException] {
      compile("module Bad\nactors [i in 1..2] A {\n  send M to A[i+1]\n}")
    }
    assert(error.getMessage.contains("A[2]"), error.getMessage)
    assert(error.getMessage.contains("A[3]"), error.getMessage)
  }

  test("reference to a copied label without its indices suggests a concrete reference") {
    val error = intercept[FrontendException] {
      compile("""module Labels
                |actors [i in 1..2] A {
                |    receive alts { T[j in 3..4] from A[1] => { seen: skip } }
                |}
                |specs { ltl P: "F A[2].seen"; }
                |""".stripMargin)
    }
    val message = error.getMessage
    assert(message.contains("A[2].seen[1]") || message.contains("A[2].seen[2]"), message)
  }

  test("an indexed label with no surviving copy is diagnosed for its specific actor") {
    val source =
      """module EmptyCopies
        |actors [i in 1..2] A {
        |    receive alts {
        |        T[j in 1..i-1] from A[1] => { seen: skip }
        |        Stop from A[1] => { skip }
        |    }
        |}
        |specs { ltl P: "F A[1].seen"; }
        |""".stripMargin
    val message = intercept[FrontendException](compile(source)).getMessage
    assert(message.contains("A[1].seen requires indices") && message.contains("no index values"), message)
    assert(!message.contains("for example"), message)
  }

  test("branch binders are checked in empty ranges while concrete addresses are evaluated only for copies") {
    val source =
      """module Shadow
        |actors [i in 1..1] A {
        |    receive alts {
        |        T[j in 1..0] from A[i] => {
        |            receive alts { U from A[j in 1..1] => { send U to A[999] } }
        |        }
        |        Stop from A[i] => { skip }
        |    }
        |}
        |""".stripMargin
    val message = intercept[FrontendException](compile(source)).getMessage
    assert(message.contains("index 'j' is already bound"), message)
    assert(compile(source.replace("A[j in", "A[k in")).ir.keySet == Set(actor("A", 1)))
  }

  test("a labeled send at the end of a copied branch points to the generated skip or send") {
    val source =
      """module Copies
        |actors [i in 1..1] A {
        |    receive alts {
        |        T[j in 0..1] from A[i] => {
        |            seen: send M to B[1..j]
        |        }
        |        otherwise => { skip }
        |    }
        |}
        |actors [k in 1..1] B {}
        |""".stripMargin
    val result = compile(source)
    val a = actor("A", 1)
    val empty = result.ir(a)(result.labels(a)(label("seen", 1))).asInstanceOf[IRSkip]
    val sent = result.ir(a)(result.labels(a)(label("seen", 2))).asInstanceOf[IRQueuePush]
    assert(empty.lineNumber == 5 && sent.lineNumber == 5)
  }

  private val invalid = Seq(
    "grouped receive headers without a body" -> "actor A { receive alts { M from A => N from A => } }",
    "otherwise sharing a body with an ordinary header" -> "actor A { receive alts { M from A => otherwise => {} } }",
    "a group whose ranges all disappear with only otherwise left" ->
      "actors [i in 1..1] A { receive alts { M[j in 2..1] from A[i] => N from A[k in 1..0] => {} otherwise => {} } }",
    "last member exceeds its family" -> "actors [i in 1..2] A { send M to A[i+1] }",
    "out-of-bounds destination of a zero-count send" -> "actors [i in 1..1] A { send 0 M to A[i+1] }",
    "unbound message index in a zero-count receive" -> "actor A { receive 0 M[j] from A }",
    "cyclic family addressed from outside" -> "actors [i in 1..2 cyclic] A {} actor B { send M to A[0] }",
    "different cyclic family addressed from a family" ->
      "actors [i in 1..2 cyclic] A {} actors [k in 1..3 cyclic] B { send M to A[k] }",
    "range does not wrap on cyclic family" -> "actors [i in 1..2 cyclic] A { send M to A[1..3] }",
    "sender range does not wrap" -> "actors [i in 1..2 cyclic] A { receive alts { M from A[j in 0..1] => { skip } } }",
    "out-of-range specialization" -> "actors [i in 1..2] A {} instance Head of A[0] {}",
    "duplicate specialization" -> "actors [i in 1..2] A {} instance Head of A[1] {} instance Leader of A[1] {}",
    "family index in specialization" -> "actors [i in 1..2] A {} instance Head of A[1] { send M[i] to Head }",
    "out-of-range address in specialization" -> "actors [i in 1..2 cyclic] A {} instance H of A[1] { send M to A[3] }",
    "index in temporal formula is not bound" -> """actors [i in 1..2] A {} specs { ltl P: "F A[i].ACTOR_END"; }""",
    "superseded label in temporal formula" ->
      """actors [i in 1..2] A { old: skip } instance H of A[1] {} specs { ltl P: "F H.old"; }""",
    "consecutive labels at the end of an actor" -> "actor A { skip first: last: }",
    "a trailing loop-body label followed by an outer statement" -> "actor A { repeat 2 { skip done: } skip }",
    "a trailing label followed by a statement in a sibling branch" -> "actor A { choose { done: } or { skip } }",
    "all ordinary alternatives disappear" ->
      "actors [i in 1..1] A { receive alts { T[j in 2..1] from A[1] => {} otherwise => {} } }",
    "empty receive" -> "actor A { receive alts {} }",
    "only otherwise" -> "actor A { receive alts { otherwise => { skip } } }",
    "branch-local index escapes" -> "actors [i in 1..2] A { receive alts { T[j in 1..2] from A[i] => {} } send T[j] to A[i] }",
    "family index rebound in branch" -> "actors [i in 1..2] A { receive alts { T[i in 1..2] from A[1] => {} } }",
    "two bindings share a name" -> "actors [i in 1..2] A { receive alts { T[j in 1..2] from A[j in 1..2] => {} } }",
    "nested branch shadows outer name" ->
      "actors [i in 1..2] A { receive alts { T[j in 1..2] from A[i] => { receive alts { U from A[j in 1..2] => {} } } } }",
    "nested square brackets in message" -> "actors [i in 1..2] A { send T[A[i]] to A[i] }",
    "nested square brackets in ranged branch" ->
      "actors [i in 1..2] A { receive alts { T[A[j in 1..2]] from A[i] => {} } }",
    "division by zero" -> "actors [i in 1..2] A { send M[2/(i-1)] to A[i] }",
    "remainder by zero" -> "actors [i in 1..2] A { send M[i%0] to A[i] }"
  )

  invalid.foreach { (description, body) =>
    test(s"the frontend rejects $description") {
      val error = intercept[FrontendException] { compile("module Invalid\n" + body) }
      assert(Option(error.getMessage).exists(_.nonEmpty))
    }
  }
}
