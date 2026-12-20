---------------- MODULE TreeWave_param_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..9
Links == {e \in Nodes \X Nodes: e[1] + 1 = e[2] \/ e[2] + 1 = e[1]}

(* --algorithm TreeWave_param_x3 {
  variables q = [e \in Links |-> <<>>];

  macro Send(who, dst, msg) {
    await Len(q[<<who, dst>>]) < K;
    q[<<who, dst>>] := Append(q[<<who, dst>>], msg);
  }

  macro Receive(who, src, msg) {
    await Len(q[<<src, who>>]) > 0;
    await Head(q[<<src, who>>]) = msg;
    q[<<src, who>>] := Tail(q[<<src, who>>]);
  }

  fair process (Leaf \in {1, 9})
  variables parent = IF self = 1 THEN 2 ELSE 8;
  {
  leaf_send:
    Send(self, parent, "TOK");
  leaf_receive:
    Receive(self, parent, "TOK");
  }

  fair process (Relay \in (2..8) \ {5})
  variables up = IF self < 5 THEN self+1 ELSE self-1,
            down = IF self < 5 THEN self-1 ELSE self+1;
  {
  collect:
    Receive(self, down, "TOK");
  forward:
    Send(self, up, "TOK");
  reply:
    Receive(self, up, "TOK");
  return_token:
    Send(self, down, "TOK");
  }

  fair process (Controller \in {5})
  variables first = "", second = "";
  {
  first_receive:
    with (n \in {4, 6}) {
      Receive(self, n, "TOK");
      first := n;
      second := IF n = 4 THEN 6 ELSE 4;
    };
  second_receive:
    Receive(self, second, "TOK");
  first_reply:
    Send(self, first, "TOK");
  second_reply:
    Send(self, second, "TOK");
  }
} *)
 

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))


FinishingProperty == <>(\A n \in Nodes: pc[n] = "Done")

ValidityProperty == []((\A n \in Nodes: pc[n] = "Done") => (\A e \in Links: q[e] = <<>>))
=============================================================================
