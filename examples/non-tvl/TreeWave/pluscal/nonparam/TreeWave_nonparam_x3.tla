---------------- MODULE TreeWave_nonparam_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..9
Links == {e \in Nodes \X Nodes: e[1] + 1 = e[2] \/ e[2] + 1 = e[1]}

(* --algorithm TreeWave_nonparam_x3 {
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

  fair process (V3 = 3) {
  collect_3:
    Receive(3, 2, "TOK");
  forward_3:
    Send(3, 4, "TOK");
  reply_3:
    Receive(3, 4, "TOK");
  return_token_3:
    Send(3, 2, "TOK");
  }

  fair process (V4 = 4) {
  collect_4:
    Receive(4, 3, "TOK");
  forward_4:
    Send(4, 5, "TOK");
  reply_4:
    Receive(4, 5, "TOK");
  return_token_4:
    Send(4, 3, "TOK");
  }

  fair process (V6 = 6) {
  collect_6:
    Receive(6, 7, "TOK");
  forward_6:
    Send(6, 5, "TOK");
  reply_6:
    Receive(6, 5, "TOK");
  return_token_6:
    Send(6, 7, "TOK");
  }

  fair process (V7 = 7) {
  collect_7:
    Receive(7, 8, "TOK");
  forward_7:
    Send(7, 6, "TOK");
  reply_7:
    Receive(7, 6, "TOK");
  return_token_7:
    Send(7, 8, "TOK");
  }

  fair process (V8 = 8) {
  collect_8:
    Receive(8, 9, "TOK");
  forward_8:
    Send(8, 7, "TOK");
  reply_8:
    Receive(8, 7, "TOK");
  return_token_8:
    Send(8, 9, "TOK");
  }

  fair process (V9 = 9) {
  forward_9:
    Send(9, 8, "TOK");
  reply_9:
    Receive(9, 8, "TOK");
  }

  fair process (Controller_B = 5)
  variables first_B = "", second_B = "";
  {
  first_receive_B:
    with (n \in {4, 6}) {
      Receive(5, n, "TOK");
      first_B := n;
      second_B := IF n = 4 THEN 6 ELSE 4;
    };
  second_receive_B:
    Receive(5, second_B, "TOK");
  first_reply_B:
    Send(5, first_B, "TOK");
  second_reply_B:
    Send(5, second_B, "TOK");
  }

} *)
 

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))


FinishingProperty == <>(\A n \in Nodes: pc[n] = "Done")

ValidityProperty == []((\A n \in Nodes: pc[n] = "Done") => (\A e \in Links: q[e] = <<>>))
=============================================================================
