---------------- MODULE ReliableBroadcastTwoPhase_nonparam_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..12
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm ReliableBroadcastTwoPhase_nonparam_x3 {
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

  fair process (Node_N1 = 1)
  variables targets_N1 = <<>>, out_N1 = "", j_N1 = 1, count_N1 = 0;
  {
  start_N1:
    targets_N1 := <<2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>;
    send_init_N1:
      while (j_N1 <= Len(targets_N1)) {
        Send(1, targets_N1[j_N1], "INIT");
        j_N1 := j_N1 + 1;
      };
  choose_path_N1:
    either {
      goto echo_phase_N1;
    } or {
      goto vote_fallback_N1;
    };
  echo_phase_N1:
    count_N1 := 0;
  collect_echo_N1:
    while (count_N1 < 10) {
      with (n \in Nodes \ {1}) { Receive(1, n, "ECHO"); };
      count_N1 := count_N1 + 1;
    };
    out_N1 := "VOTE";
    goto broadcast_vote_N1;
  broadcast_vote_N1:
    targets_N1 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 1);
    j_N1 := 1;
  send_vote_N1:
    while (j_N1 <= Len(targets_N1)) {
      Send(1, targets_N1[j_N1], out_N1);
      j_N1 := j_N1 + 1;
    };
    count_N1 := 0;
  collect_vote_N1:
    while (count_N1 < 10) {
      with (n \in Nodes \ {1}) { Receive(1, n, "VOTE"); };
      count_N1 := count_N1 + 1;
    };
    goto Done;
  vote_fallback_N1:
    while (count_N1 < 9) {
      with (n \in Nodes \ {1}) { Receive(1, n, "VOTE"); };
      count_N1 := count_N1 + 1;
    };
  fallback_loop_N1:
    while (TRUE) {
      with (n \in Nodes \ {1}) { Receive(1, n, "VOTE"); };
    fallback_broadcast_N1:
      targets_N1 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 1);
      j_N1 := 1;
    fallback_send_N1:
      while (j_N1 <= Len(targets_N1)) {
        Send(1, targets_N1[j_N1], "VOTE");
        j_N1 := j_N1 + 1;
      };
      skip;

    };
  }

  fair process (Node_N2 = 2)
  variables targets_N2 = <<>>, out_N2 = "", j_N2 = 1, count_N2 = 0;
  {
  start_N2:
    skip;

  choose_path_N2:
    either {
      skip;
    receive_init_N2:
        Receive(2, 1, "INIT");
        out_N2 := "ECHO";
        goto broadcast_echo_N2;
    } or {
      goto vote_fallback_N2;
    };
  broadcast_echo_N2:
    targets_N2 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 2);
    j_N2 := 1;
  send_echo_N2:
    while (j_N2 <= Len(targets_N2)) {
      Send(2, targets_N2[j_N2], out_N2);
      j_N2 := j_N2 + 1;
    };
  echo_phase_N2:
    count_N2 := 0;
  collect_echo_N2:
    while (count_N2 < 10) {
      with (n \in Nodes \ {2}) { Receive(2, n, "ECHO"); };
      count_N2 := count_N2 + 1;
    };
    out_N2 := "VOTE";
    goto broadcast_vote_N2;
  broadcast_vote_N2:
    targets_N2 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 2);
    j_N2 := 1;
  send_vote_N2:
    while (j_N2 <= Len(targets_N2)) {
      Send(2, targets_N2[j_N2], out_N2);
      j_N2 := j_N2 + 1;
    };
    count_N2 := 0;
  collect_vote_N2:
    while (count_N2 < 10) {
      with (n \in Nodes \ {2}) { Receive(2, n, "VOTE"); };
      count_N2 := count_N2 + 1;
    };
    goto Done;
  vote_fallback_N2:
    while (count_N2 < 9) {
      with (n \in Nodes \ {2}) { Receive(2, n, "VOTE"); };
      count_N2 := count_N2 + 1;
    };
  fallback_loop_N2:
    while (TRUE) {
      with (n \in Nodes \ {2}) { Receive(2, n, "VOTE"); };
    fallback_broadcast_N2:
      targets_N2 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 2);
      j_N2 := 1;
    fallback_send_N2:
      while (j_N2 <= Len(targets_N2)) {
        Send(2, targets_N2[j_N2], "VOTE");
        j_N2 := j_N2 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N3 = 3)
  variables targets_N3 = <<>>, out_N3 = "", j_N3 = 1, count_N3 = 0;
  {
  start_N3:
    skip;

  choose_path_N3:
    either {
      skip;
    receive_init_N3:
        Receive(3, 1, "INIT");
        out_N3 := "ECHO";
        goto broadcast_echo_N3;
    } or {
      goto vote_fallback_N3;
    };
  broadcast_echo_N3:
    targets_N3 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 3);
    j_N3 := 1;
  send_echo_N3:
    while (j_N3 <= Len(targets_N3)) {
      Send(3, targets_N3[j_N3], out_N3);
      j_N3 := j_N3 + 1;
    };
  echo_phase_N3:
    count_N3 := 0;
  collect_echo_N3:
    while (count_N3 < 10) {
      with (n \in Nodes \ {3}) { Receive(3, n, "ECHO"); };
      count_N3 := count_N3 + 1;
    };
    out_N3 := "VOTE";
    goto broadcast_vote_N3;
  broadcast_vote_N3:
    targets_N3 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 3);
    j_N3 := 1;
  send_vote_N3:
    while (j_N3 <= Len(targets_N3)) {
      Send(3, targets_N3[j_N3], out_N3);
      j_N3 := j_N3 + 1;
    };
    count_N3 := 0;
  collect_vote_N3:
    while (count_N3 < 10) {
      with (n \in Nodes \ {3}) { Receive(3, n, "VOTE"); };
      count_N3 := count_N3 + 1;
    };
    goto Done;
  vote_fallback_N3:
    while (count_N3 < 9) {
      with (n \in Nodes \ {3}) { Receive(3, n, "VOTE"); };
      count_N3 := count_N3 + 1;
    };
  fallback_loop_N3:
    while (TRUE) {
      with (n \in Nodes \ {3}) { Receive(3, n, "VOTE"); };
    fallback_broadcast_N3:
      targets_N3 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 3);
      j_N3 := 1;
    fallback_send_N3:
      while (j_N3 <= Len(targets_N3)) {
        Send(3, targets_N3[j_N3], "VOTE");
        j_N3 := j_N3 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N4 = 4)
  variables targets_N4 = <<>>, out_N4 = "", j_N4 = 1, count_N4 = 0;
  {
  start_N4:
    skip;

  choose_path_N4:
    either {
      skip;
    receive_init_N4:
        Receive(4, 1, "INIT");
        out_N4 := "ECHO";
        goto broadcast_echo_N4;
    } or {
      goto vote_fallback_N4;
    };
  broadcast_echo_N4:
    targets_N4 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 4);
    j_N4 := 1;
  send_echo_N4:
    while (j_N4 <= Len(targets_N4)) {
      Send(4, targets_N4[j_N4], out_N4);
      j_N4 := j_N4 + 1;
    };
  echo_phase_N4:
    count_N4 := 0;
  collect_echo_N4:
    while (count_N4 < 10) {
      with (n \in Nodes \ {4}) { Receive(4, n, "ECHO"); };
      count_N4 := count_N4 + 1;
    };
    out_N4 := "VOTE";
    goto broadcast_vote_N4;
  broadcast_vote_N4:
    targets_N4 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 4);
    j_N4 := 1;
  send_vote_N4:
    while (j_N4 <= Len(targets_N4)) {
      Send(4, targets_N4[j_N4], out_N4);
      j_N4 := j_N4 + 1;
    };
    count_N4 := 0;
  collect_vote_N4:
    while (count_N4 < 10) {
      with (n \in Nodes \ {4}) { Receive(4, n, "VOTE"); };
      count_N4 := count_N4 + 1;
    };
    goto Done;
  vote_fallback_N4:
    while (count_N4 < 9) {
      with (n \in Nodes \ {4}) { Receive(4, n, "VOTE"); };
      count_N4 := count_N4 + 1;
    };
  fallback_loop_N4:
    while (TRUE) {
      with (n \in Nodes \ {4}) { Receive(4, n, "VOTE"); };
    fallback_broadcast_N4:
      targets_N4 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 4);
      j_N4 := 1;
    fallback_send_N4:
      while (j_N4 <= Len(targets_N4)) {
        Send(4, targets_N4[j_N4], "VOTE");
        j_N4 := j_N4 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N5 = 5)
  variables targets_N5 = <<>>, out_N5 = "", j_N5 = 1, count_N5 = 0;
  {
  start_N5:
    skip;

  choose_path_N5:
    either {
      skip;
    receive_init_N5:
        Receive(5, 1, "INIT");
        out_N5 := "ECHO";
        goto broadcast_echo_N5;
    } or {
      goto vote_fallback_N5;
    };
  broadcast_echo_N5:
    targets_N5 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 5);
    j_N5 := 1;
  send_echo_N5:
    while (j_N5 <= Len(targets_N5)) {
      Send(5, targets_N5[j_N5], out_N5);
      j_N5 := j_N5 + 1;
    };
  echo_phase_N5:
    count_N5 := 0;
  collect_echo_N5:
    while (count_N5 < 10) {
      with (n \in Nodes \ {5}) { Receive(5, n, "ECHO"); };
      count_N5 := count_N5 + 1;
    };
    out_N5 := "VOTE";
    goto broadcast_vote_N5;
  broadcast_vote_N5:
    targets_N5 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 5);
    j_N5 := 1;
  send_vote_N5:
    while (j_N5 <= Len(targets_N5)) {
      Send(5, targets_N5[j_N5], out_N5);
      j_N5 := j_N5 + 1;
    };
    count_N5 := 0;
  collect_vote_N5:
    while (count_N5 < 10) {
      with (n \in Nodes \ {5}) { Receive(5, n, "VOTE"); };
      count_N5 := count_N5 + 1;
    };
    goto Done;
  vote_fallback_N5:
    while (count_N5 < 9) {
      with (n \in Nodes \ {5}) { Receive(5, n, "VOTE"); };
      count_N5 := count_N5 + 1;
    };
  fallback_loop_N5:
    while (TRUE) {
      with (n \in Nodes \ {5}) { Receive(5, n, "VOTE"); };
    fallback_broadcast_N5:
      targets_N5 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 5);
      j_N5 := 1;
    fallback_send_N5:
      while (j_N5 <= Len(targets_N5)) {
        Send(5, targets_N5[j_N5], "VOTE");
        j_N5 := j_N5 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N6 = 6)
  variables targets_N6 = <<>>, out_N6 = "", j_N6 = 1, count_N6 = 0;
  {
  start_N6:
    skip;

  choose_path_N6:
    either {
      skip;
    receive_init_N6:
        Receive(6, 1, "INIT");
        out_N6 := "ECHO";
        goto broadcast_echo_N6;
    } or {
      goto vote_fallback_N6;
    };
  broadcast_echo_N6:
    targets_N6 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 6);
    j_N6 := 1;
  send_echo_N6:
    while (j_N6 <= Len(targets_N6)) {
      Send(6, targets_N6[j_N6], out_N6);
      j_N6 := j_N6 + 1;
    };
  echo_phase_N6:
    count_N6 := 0;
  collect_echo_N6:
    while (count_N6 < 10) {
      with (n \in Nodes \ {6}) { Receive(6, n, "ECHO"); };
      count_N6 := count_N6 + 1;
    };
    out_N6 := "VOTE";
    goto broadcast_vote_N6;
  broadcast_vote_N6:
    targets_N6 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 6);
    j_N6 := 1;
  send_vote_N6:
    while (j_N6 <= Len(targets_N6)) {
      Send(6, targets_N6[j_N6], out_N6);
      j_N6 := j_N6 + 1;
    };
    count_N6 := 0;
  collect_vote_N6:
    while (count_N6 < 10) {
      with (n \in Nodes \ {6}) { Receive(6, n, "VOTE"); };
      count_N6 := count_N6 + 1;
    };
    goto Done;
  vote_fallback_N6:
    while (count_N6 < 9) {
      with (n \in Nodes \ {6}) { Receive(6, n, "VOTE"); };
      count_N6 := count_N6 + 1;
    };
  fallback_loop_N6:
    while (TRUE) {
      with (n \in Nodes \ {6}) { Receive(6, n, "VOTE"); };
    fallback_broadcast_N6:
      targets_N6 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 6);
      j_N6 := 1;
    fallback_send_N6:
      while (j_N6 <= Len(targets_N6)) {
        Send(6, targets_N6[j_N6], "VOTE");
        j_N6 := j_N6 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N7 = 7)
  variables targets_N7 = <<>>, out_N7 = "", j_N7 = 1, count_N7 = 0;
  {
  start_N7:
    skip;

  choose_path_N7:
    either {
      skip;
    receive_init_N7:
        Receive(7, 1, "INIT");
        out_N7 := "ECHO";
        goto broadcast_echo_N7;
    } or {
      goto vote_fallback_N7;
    };
  broadcast_echo_N7:
    targets_N7 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 7);
    j_N7 := 1;
  send_echo_N7:
    while (j_N7 <= Len(targets_N7)) {
      Send(7, targets_N7[j_N7], out_N7);
      j_N7 := j_N7 + 1;
    };
  echo_phase_N7:
    count_N7 := 0;
  collect_echo_N7:
    while (count_N7 < 10) {
      with (n \in Nodes \ {7}) { Receive(7, n, "ECHO"); };
      count_N7 := count_N7 + 1;
    };
    out_N7 := "VOTE";
    goto broadcast_vote_N7;
  broadcast_vote_N7:
    targets_N7 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 7);
    j_N7 := 1;
  send_vote_N7:
    while (j_N7 <= Len(targets_N7)) {
      Send(7, targets_N7[j_N7], out_N7);
      j_N7 := j_N7 + 1;
    };
    count_N7 := 0;
  collect_vote_N7:
    while (count_N7 < 10) {
      with (n \in Nodes \ {7}) { Receive(7, n, "VOTE"); };
      count_N7 := count_N7 + 1;
    };
    goto Done;
  vote_fallback_N7:
    while (count_N7 < 9) {
      with (n \in Nodes \ {7}) { Receive(7, n, "VOTE"); };
      count_N7 := count_N7 + 1;
    };
  fallback_loop_N7:
    while (TRUE) {
      with (n \in Nodes \ {7}) { Receive(7, n, "VOTE"); };
    fallback_broadcast_N7:
      targets_N7 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 7);
      j_N7 := 1;
    fallback_send_N7:
      while (j_N7 <= Len(targets_N7)) {
        Send(7, targets_N7[j_N7], "VOTE");
        j_N7 := j_N7 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N8 = 8)
  variables targets_N8 = <<>>, out_N8 = "", j_N8 = 1, count_N8 = 0;
  {
  start_N8:
    skip;

  choose_path_N8:
    either {
      skip;
    receive_init_N8:
        Receive(8, 1, "INIT");
        out_N8 := "ECHO";
        goto broadcast_echo_N8;
    } or {
      goto vote_fallback_N8;
    };
  broadcast_echo_N8:
    targets_N8 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 8);
    j_N8 := 1;
  send_echo_N8:
    while (j_N8 <= Len(targets_N8)) {
      Send(8, targets_N8[j_N8], out_N8);
      j_N8 := j_N8 + 1;
    };
  echo_phase_N8:
    count_N8 := 0;
  collect_echo_N8:
    while (count_N8 < 10) {
      with (n \in Nodes \ {8}) { Receive(8, n, "ECHO"); };
      count_N8 := count_N8 + 1;
    };
    out_N8 := "VOTE";
    goto broadcast_vote_N8;
  broadcast_vote_N8:
    targets_N8 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 8);
    j_N8 := 1;
  send_vote_N8:
    while (j_N8 <= Len(targets_N8)) {
      Send(8, targets_N8[j_N8], out_N8);
      j_N8 := j_N8 + 1;
    };
    count_N8 := 0;
  collect_vote_N8:
    while (count_N8 < 10) {
      with (n \in Nodes \ {8}) { Receive(8, n, "VOTE"); };
      count_N8 := count_N8 + 1;
    };
    goto Done;
  vote_fallback_N8:
    while (count_N8 < 9) {
      with (n \in Nodes \ {8}) { Receive(8, n, "VOTE"); };
      count_N8 := count_N8 + 1;
    };
  fallback_loop_N8:
    while (TRUE) {
      with (n \in Nodes \ {8}) { Receive(8, n, "VOTE"); };
    fallback_broadcast_N8:
      targets_N8 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 8);
      j_N8 := 1;
    fallback_send_N8:
      while (j_N8 <= Len(targets_N8)) {
        Send(8, targets_N8[j_N8], "VOTE");
        j_N8 := j_N8 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N9 = 9)
  variables targets_N9 = <<>>, out_N9 = "", j_N9 = 1, count_N9 = 0;
  {
  start_N9:
    skip;

  choose_path_N9:
    either {
      skip;
    receive_init_N9:
        Receive(9, 1, "INIT");
        out_N9 := "ECHO";
        goto broadcast_echo_N9;
    } or {
      goto vote_fallback_N9;
    };
  broadcast_echo_N9:
    targets_N9 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 9);
    j_N9 := 1;
  send_echo_N9:
    while (j_N9 <= Len(targets_N9)) {
      Send(9, targets_N9[j_N9], out_N9);
      j_N9 := j_N9 + 1;
    };
  echo_phase_N9:
    count_N9 := 0;
  collect_echo_N9:
    while (count_N9 < 10) {
      with (n \in Nodes \ {9}) { Receive(9, n, "ECHO"); };
      count_N9 := count_N9 + 1;
    };
    out_N9 := "VOTE";
    goto broadcast_vote_N9;
  broadcast_vote_N9:
    targets_N9 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 9);
    j_N9 := 1;
  send_vote_N9:
    while (j_N9 <= Len(targets_N9)) {
      Send(9, targets_N9[j_N9], out_N9);
      j_N9 := j_N9 + 1;
    };
    count_N9 := 0;
  collect_vote_N9:
    while (count_N9 < 10) {
      with (n \in Nodes \ {9}) { Receive(9, n, "VOTE"); };
      count_N9 := count_N9 + 1;
    };
    goto Done;
  vote_fallback_N9:
    while (count_N9 < 9) {
      with (n \in Nodes \ {9}) { Receive(9, n, "VOTE"); };
      count_N9 := count_N9 + 1;
    };
  fallback_loop_N9:
    while (TRUE) {
      with (n \in Nodes \ {9}) { Receive(9, n, "VOTE"); };
    fallback_broadcast_N9:
      targets_N9 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 9);
      j_N9 := 1;
    fallback_send_N9:
      while (j_N9 <= Len(targets_N9)) {
        Send(9, targets_N9[j_N9], "VOTE");
        j_N9 := j_N9 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N10 = 10)
  variables targets_N10 = <<>>, out_N10 = "", j_N10 = 1, count_N10 = 0;
  {
  start_N10:
    skip;

  choose_path_N10:
    either {
      skip;
    receive_init_N10:
        Receive(10, 1, "INIT");
        out_N10 := "ECHO";
        goto broadcast_echo_N10;
    } or {
      goto vote_fallback_N10;
    };
  broadcast_echo_N10:
    targets_N10 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 10);
    j_N10 := 1;
  send_echo_N10:
    while (j_N10 <= Len(targets_N10)) {
      Send(10, targets_N10[j_N10], out_N10);
      j_N10 := j_N10 + 1;
    };
  echo_phase_N10:
    count_N10 := 0;
  collect_echo_N10:
    while (count_N10 < 10) {
      with (n \in Nodes \ {10}) { Receive(10, n, "ECHO"); };
      count_N10 := count_N10 + 1;
    };
    out_N10 := "VOTE";
    goto broadcast_vote_N10;
  broadcast_vote_N10:
    targets_N10 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 10);
    j_N10 := 1;
  send_vote_N10:
    while (j_N10 <= Len(targets_N10)) {
      Send(10, targets_N10[j_N10], out_N10);
      j_N10 := j_N10 + 1;
    };
    count_N10 := 0;
  collect_vote_N10:
    while (count_N10 < 10) {
      with (n \in Nodes \ {10}) { Receive(10, n, "VOTE"); };
      count_N10 := count_N10 + 1;
    };
    goto Done;
  vote_fallback_N10:
    while (count_N10 < 9) {
      with (n \in Nodes \ {10}) { Receive(10, n, "VOTE"); };
      count_N10 := count_N10 + 1;
    };
  fallback_loop_N10:
    while (TRUE) {
      with (n \in Nodes \ {10}) { Receive(10, n, "VOTE"); };
    fallback_broadcast_N10:
      targets_N10 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 10);
      j_N10 := 1;
    fallback_send_N10:
      while (j_N10 <= Len(targets_N10)) {
        Send(10, targets_N10[j_N10], "VOTE");
        j_N10 := j_N10 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N11 = 11)
  variables targets_N11 = <<>>, out_N11 = "", j_N11 = 1, count_N11 = 0;
  {
  start_N11:
    skip;

  choose_path_N11:
    either {
      skip;
    receive_init_N11:
        Receive(11, 1, "INIT");
        out_N11 := "ECHO";
        goto broadcast_echo_N11;
    } or {
      goto vote_fallback_N11;
    };
  broadcast_echo_N11:
    targets_N11 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 11);
    j_N11 := 1;
  send_echo_N11:
    while (j_N11 <= Len(targets_N11)) {
      Send(11, targets_N11[j_N11], out_N11);
      j_N11 := j_N11 + 1;
    };
  echo_phase_N11:
    count_N11 := 0;
  collect_echo_N11:
    while (count_N11 < 10) {
      with (n \in Nodes \ {11}) { Receive(11, n, "ECHO"); };
      count_N11 := count_N11 + 1;
    };
    out_N11 := "VOTE";
    goto broadcast_vote_N11;
  broadcast_vote_N11:
    targets_N11 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 11);
    j_N11 := 1;
  send_vote_N11:
    while (j_N11 <= Len(targets_N11)) {
      Send(11, targets_N11[j_N11], out_N11);
      j_N11 := j_N11 + 1;
    };
    count_N11 := 0;
  collect_vote_N11:
    while (count_N11 < 10) {
      with (n \in Nodes \ {11}) { Receive(11, n, "VOTE"); };
      count_N11 := count_N11 + 1;
    };
    goto Done;
  vote_fallback_N11:
    while (count_N11 < 9) {
      with (n \in Nodes \ {11}) { Receive(11, n, "VOTE"); };
      count_N11 := count_N11 + 1;
    };
  fallback_loop_N11:
    while (TRUE) {
      with (n \in Nodes \ {11}) { Receive(11, n, "VOTE"); };
    fallback_broadcast_N11:
      targets_N11 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 11);
      j_N11 := 1;
    fallback_send_N11:
      while (j_N11 <= Len(targets_N11)) {
        Send(11, targets_N11[j_N11], "VOTE");
        j_N11 := j_N11 + 1;
      };
      goto Done;
    };
  }

  fair process (Node_N12 = 12)
  variables targets_N12 = <<>>, out_N12 = "", j_N12 = 1, count_N12 = 0;
  {
  start_N12:
    skip;

  choose_path_N12:
    either {
      skip;
    receive_init_N12:
        Receive(12, 1, "INIT");
        out_N12 := "ECHO";
        goto broadcast_echo_N12;
    } or {
      goto vote_fallback_N12;
    };
  broadcast_echo_N12:
    targets_N12 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 12);
    j_N12 := 1;
  send_echo_N12:
    while (j_N12 <= Len(targets_N12)) {
      Send(12, targets_N12[j_N12], out_N12);
      j_N12 := j_N12 + 1;
    };
  echo_phase_N12:
    count_N12 := 0;
  collect_echo_N12:
    while (count_N12 < 10) {
      with (n \in Nodes \ {12}) { Receive(12, n, "ECHO"); };
      count_N12 := count_N12 + 1;
    };
    out_N12 := "VOTE";
    goto broadcast_vote_N12;
  broadcast_vote_N12:
    targets_N12 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 12);
    j_N12 := 1;
  send_vote_N12:
    while (j_N12 <= Len(targets_N12)) {
      Send(12, targets_N12[j_N12], out_N12);
      j_N12 := j_N12 + 1;
    };
    count_N12 := 0;
  collect_vote_N12:
    while (count_N12 < 10) {
      with (n \in Nodes \ {12}) { Receive(12, n, "VOTE"); };
      count_N12 := count_N12 + 1;
    };
    goto Done;
  vote_fallback_N12:
    while (count_N12 < 9) {
      with (n \in Nodes \ {12}) { Receive(12, n, "VOTE"); };
      count_N12 := count_N12 + 1;
    };
  fallback_loop_N12:
    while (TRUE) {
      with (n \in Nodes \ {12}) { Receive(12, n, "VOTE"); };
    fallback_broadcast_N12:
      targets_N12 := SelectSeq(<<1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12>>, LAMBDA n: n # 12);
      j_N12 := 1;
    fallback_send_N12:
      while (j_N12 <= Len(targets_N12)) {
        Send(12, targets_N12[j_N12], "VOTE");
        j_N12 := j_N12 + 1;
      };
      goto Done;
    };
  }

} *)

Agreement == (pc[1] = "Done") ~> (\A n \in {2,3,4,5,6,7,8,9,10,11,12}: pc[n] = "Done")
=============================================================================
