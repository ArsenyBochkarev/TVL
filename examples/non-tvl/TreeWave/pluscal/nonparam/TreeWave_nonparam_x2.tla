---------------- MODULE TreeWave_nonparam_x2 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..6
Links == {e \in Nodes \X Nodes: e[1] + 1 = e[2] \/ e[2] + 1 = e[1]}

(* --algorithm TreeWave_nonparam_x2 {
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

  fair process (V1 = 1) {
  forward_1:
    Send(1, 2, "TOK");
  reply_1:
    Receive(1, 2, "TOK");
  }

  fair process (V2 = 2) {
  collect_2:
    Receive(2, 1, "TOK");
  forward_2:
    Send(2, 3, "TOK");
  reply_2:
    Receive(2, 3, "TOK");
  return_token_2:
    Send(2, 1, "TOK");
  }

  fair process (V4 = 4) {
  collect_4:
    Receive(4, 5, "TOK");
  forward_4:
    Send(4, 3, "TOK");
  reply_4:
    Receive(4, 3, "TOK");
  return_token_4:
    Send(4, 5, "TOK");
  }

  fair process (V5 = 5) {
  collect_5:
    Receive(5, 6, "TOK");
  forward_5:
    Send(5, 4, "TOK");
  reply_5:
    Receive(5, 4, "TOK");
  return_token_5:
    Send(5, 6, "TOK");
  }

  fair process (V6 = 6) {
  forward_6:
    Send(6, 5, "TOK");
  reply_6:
    Receive(6, 5, "TOK");
  }

  fair process (Controller_B = 3)
  variables first_B = "", second_B = "";
  {
  first_receive_B:
    with (n \in {2, 4}) {
      Receive(3, n, "TOK");
      first_B := n;
      second_B := IF n = 2 THEN 4 ELSE 2;
    };
  second_receive_B:
    Receive(3, second_B, "TOK");
  first_reply_B:
    Send(3, first_B, "TOK");
  second_reply_B:
    Send(3, second_B, "TOK");
  }

} *)
 

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))


FinishingProperty == <>(\A n \in Nodes: pc[n] = "Done")

ValidityProperty == []((\A n \in Nodes: pc[n] = "Done") => (\A e \in Links: q[e] = <<>>))
=============================================================================
