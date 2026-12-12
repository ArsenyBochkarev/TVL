---------------- MODULE ReliableBroadcastTwoPhase_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..4
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm ReliableBroadcastTwoPhase_nonparam {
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
    targets_N1 := <<2, 3, 4>>;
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
    while (count_N1 < 2) {
      with (n \in Nodes \ {1}) { Receive(1, n, "ECHO"); };
      count_N1 := count_N1 + 1;
    };
    out_N1 := "VOTE";
    goto broadcast_vote_N1;
  broadcast_vote_N1:
    targets_N1 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 1);
    j_N1 := 1;
  send_vote_N1:
    while (j_N1 <= Len(targets_N1)) {
      Send(1, targets_N1[j_N1], out_N1);
      j_N1 := j_N1 + 1;
    };
    count_N1 := 0;
  collect_vote_N1:
    while (count_N1 < 2) {
      with (n \in Nodes \ {1}) { Receive(1, n, "VOTE"); };
      count_N1 := count_N1 + 1;
    };
    goto Done;
  vote_fallback_N1:
    with (n \in Nodes \ {1}) { Receive(1, n, "VOTE"); };
  fallback_loop_N1:
    while (TRUE) {
      with (n \in Nodes \ {1}) { Receive(1, n, "VOTE"); };
    fallback_broadcast_N1:
      targets_N1 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 1);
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
    targets_N2 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 2);
    j_N2 := 1;
  send_echo_N2:
    while (j_N2 <= Len(targets_N2)) {
      Send(2, targets_N2[j_N2], out_N2);
      j_N2 := j_N2 + 1;
    };
  echo_phase_N2:
    count_N2 := 0;
  collect_echo_N2:
    while (count_N2 < 2) {
      with (n \in Nodes \ {2}) { Receive(2, n, "ECHO"); };
      count_N2 := count_N2 + 1;
    };
    out_N2 := "VOTE";
    goto broadcast_vote_N2;
  broadcast_vote_N2:
    targets_N2 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 2);
    j_N2 := 1;
  send_vote_N2:
    while (j_N2 <= Len(targets_N2)) {
      Send(2, targets_N2[j_N2], out_N2);
      j_N2 := j_N2 + 1;
    };
    count_N2 := 0;
  collect_vote_N2:
    while (count_N2 < 2) {
      with (n \in Nodes \ {2}) { Receive(2, n, "VOTE"); };
      count_N2 := count_N2 + 1;
    };
    goto Done;
  vote_fallback_N2:
    with (n \in Nodes \ {2}) { Receive(2, n, "VOTE"); };
  fallback_loop_N2:
    while (TRUE) {
      with (n \in Nodes \ {2}) { Receive(2, n, "VOTE"); };
    fallback_broadcast_N2:
      targets_N2 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 2);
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
    targets_N3 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 3);
    j_N3 := 1;
  send_echo_N3:
    while (j_N3 <= Len(targets_N3)) {
      Send(3, targets_N3[j_N3], out_N3);
      j_N3 := j_N3 + 1;
    };
  echo_phase_N3:
    count_N3 := 0;
  collect_echo_N3:
    while (count_N3 < 2) {
      with (n \in Nodes \ {3}) { Receive(3, n, "ECHO"); };
      count_N3 := count_N3 + 1;
    };
    out_N3 := "VOTE";
    goto broadcast_vote_N3;
  broadcast_vote_N3:
    targets_N3 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 3);
    j_N3 := 1;
  send_vote_N3:
    while (j_N3 <= Len(targets_N3)) {
      Send(3, targets_N3[j_N3], out_N3);
      j_N3 := j_N3 + 1;
    };
    count_N3 := 0;
  collect_vote_N3:
    while (count_N3 < 2) {
      with (n \in Nodes \ {3}) { Receive(3, n, "VOTE"); };
      count_N3 := count_N3 + 1;
    };
    goto Done;
  vote_fallback_N3:
    with (n \in Nodes \ {3}) { Receive(3, n, "VOTE"); };
  fallback_loop_N3:
    while (TRUE) {
      with (n \in Nodes \ {3}) { Receive(3, n, "VOTE"); };
    fallback_broadcast_N3:
      targets_N3 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 3);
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
    targets_N4 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 4);
    j_N4 := 1;
  send_echo_N4:
    while (j_N4 <= Len(targets_N4)) {
      Send(4, targets_N4[j_N4], out_N4);
      j_N4 := j_N4 + 1;
    };
  echo_phase_N4:
    count_N4 := 0;
  collect_echo_N4:
    while (count_N4 < 2) {
      with (n \in Nodes \ {4}) { Receive(4, n, "ECHO"); };
      count_N4 := count_N4 + 1;
    };
    out_N4 := "VOTE";
    goto broadcast_vote_N4;
  broadcast_vote_N4:
    targets_N4 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 4);
    j_N4 := 1;
  send_vote_N4:
    while (j_N4 <= Len(targets_N4)) {
      Send(4, targets_N4[j_N4], out_N4);
      j_N4 := j_N4 + 1;
    };
    count_N4 := 0;
  collect_vote_N4:
    while (count_N4 < 2) {
      with (n \in Nodes \ {4}) { Receive(4, n, "VOTE"); };
      count_N4 := count_N4 + 1;
    };
    goto Done;
  vote_fallback_N4:
    with (n \in Nodes \ {4}) { Receive(4, n, "VOTE"); };
  fallback_loop_N4:
    while (TRUE) {
      with (n \in Nodes \ {4}) { Receive(4, n, "VOTE"); };
    fallback_broadcast_N4:
      targets_N4 := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 4);
      j_N4 := 1;
    fallback_send_N4:
      while (j_N4 <= Len(targets_N4)) {
        Send(4, targets_N4[j_N4], "VOTE");
        j_N4 := j_N4 + 1;
      };
      goto Done;
    };
  }

} *)
\* BEGIN TRANSLATION (chksum(pcal) = "7b91f4bc" /\ chksum(tla) = "5cfe0506")
VARIABLES pc, q, targets_N1, out_N1, j_N1, count_N1, targets_N2, out_N2, j_N2, 
          count_N2, targets_N3, out_N3, j_N3, count_N3, targets_N4, out_N4, 
          j_N4, count_N4

vars == << pc, q, targets_N1, out_N1, j_N1, count_N1, targets_N2, out_N2, 
           j_N2, count_N2, targets_N3, out_N3, j_N3, count_N3, targets_N4, 
           out_N4, j_N4, count_N4 >>

ProcSet == {1} \cup {2} \cup {3} \cup {4}

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Node_N1 *)
        /\ targets_N1 = <<>>
        /\ out_N1 = ""
        /\ j_N1 = 1
        /\ count_N1 = 0
        (* Process Node_N2 *)
        /\ targets_N2 = <<>>
        /\ out_N2 = ""
        /\ j_N2 = 1
        /\ count_N2 = 0
        (* Process Node_N3 *)
        /\ targets_N3 = <<>>
        /\ out_N3 = ""
        /\ j_N3 = 1
        /\ count_N3 = 0
        (* Process Node_N4 *)
        /\ targets_N4 = <<>>
        /\ out_N4 = ""
        /\ j_N4 = 1
        /\ count_N4 = 0
        /\ pc = [self \in ProcSet |-> CASE self = 1 -> "start_N1"
                                        [] self = 2 -> "start_N2"
                                        [] self = 3 -> "start_N3"
                                        [] self = 4 -> "start_N4"]

start_N1 == /\ pc[1] = "start_N1"
            /\ targets_N1' = <<2, 3, 4>>
            /\ pc' = [pc EXCEPT ![1] = "send_init_N1"]
            /\ UNCHANGED << q, out_N1, j_N1, count_N1, targets_N2, out_N2, 
                            j_N2, count_N2, targets_N3, out_N3, j_N3, count_N3, 
                            targets_N4, out_N4, j_N4, count_N4 >>

send_init_N1 == /\ pc[1] = "send_init_N1"
                /\ IF j_N1 <= Len(targets_N1)
                      THEN /\ Len(q[<<1, (targets_N1[j_N1])>>]) < K
                           /\ q' = [q EXCEPT ![<<1, (targets_N1[j_N1])>>] = Append(q[<<1, (targets_N1[j_N1])>>], "INIT")]
                           /\ j_N1' = j_N1 + 1
                           /\ pc' = [pc EXCEPT ![1] = "send_init_N1"]
                      ELSE /\ pc' = [pc EXCEPT ![1] = "choose_path_N1"]
                           /\ UNCHANGED << q, j_N1 >>
                /\ UNCHANGED << targets_N1, out_N1, count_N1, targets_N2, 
                                out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                j_N3, count_N3, targets_N4, out_N4, j_N4, 
                                count_N4 >>

choose_path_N1 == /\ pc[1] = "choose_path_N1"
                  /\ \/ /\ pc' = [pc EXCEPT ![1] = "echo_phase_N1"]
                     \/ /\ pc' = [pc EXCEPT ![1] = "vote_fallback_N1"]
                  /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                  targets_N2, out_N2, j_N2, count_N2, 
                                  targets_N3, out_N3, j_N3, count_N3, 
                                  targets_N4, out_N4, j_N4, count_N4 >>

echo_phase_N1 == /\ pc[1] = "echo_phase_N1"
                 /\ count_N1' = 0
                 /\ pc' = [pc EXCEPT ![1] = "collect_echo_N1"]
                 /\ UNCHANGED << q, targets_N1, out_N1, j_N1, targets_N2, 
                                 out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                 j_N3, count_N3, targets_N4, out_N4, j_N4, 
                                 count_N4 >>

collect_echo_N1 == /\ pc[1] = "collect_echo_N1"
                   /\ IF count_N1 < 2
                         THEN /\ \E n \in Nodes \ {1}:
                                   /\ Len(q[<<n, 1>>]) > 0
                                   /\ Head(q[<<n, 1>>]) = "ECHO"
                                   /\ q' = [q EXCEPT ![<<n, 1>>] = Tail(q[<<n, 1>>])]
                              /\ count_N1' = count_N1 + 1
                              /\ pc' = [pc EXCEPT ![1] = "collect_echo_N1"]
                              /\ UNCHANGED out_N1
                         ELSE /\ out_N1' = "VOTE"
                              /\ pc' = [pc EXCEPT ![1] = "broadcast_vote_N1"]
                              /\ UNCHANGED << q, count_N1 >>
                   /\ UNCHANGED << targets_N1, j_N1, targets_N2, out_N2, j_N2, 
                                   count_N2, targets_N3, out_N3, j_N3, 
                                   count_N3, targets_N4, out_N4, j_N4, 
                                   count_N4 >>

broadcast_vote_N1 == /\ pc[1] = "broadcast_vote_N1"
                     /\ targets_N1' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 1)
                     /\ j_N1' = 1
                     /\ pc' = [pc EXCEPT ![1] = "send_vote_N1"]
                     /\ UNCHANGED << q, out_N1, count_N1, targets_N2, out_N2, 
                                     j_N2, count_N2, targets_N3, out_N3, j_N3, 
                                     count_N3, targets_N4, out_N4, j_N4, 
                                     count_N4 >>

send_vote_N1 == /\ pc[1] = "send_vote_N1"
                /\ IF j_N1 <= Len(targets_N1)
                      THEN /\ Len(q[<<1, (targets_N1[j_N1])>>]) < K
                           /\ q' = [q EXCEPT ![<<1, (targets_N1[j_N1])>>] = Append(q[<<1, (targets_N1[j_N1])>>], out_N1)]
                           /\ j_N1' = j_N1 + 1
                           /\ pc' = [pc EXCEPT ![1] = "send_vote_N1"]
                           /\ UNCHANGED count_N1
                      ELSE /\ count_N1' = 0
                           /\ pc' = [pc EXCEPT ![1] = "collect_vote_N1"]
                           /\ UNCHANGED << q, j_N1 >>
                /\ UNCHANGED << targets_N1, out_N1, targets_N2, out_N2, j_N2, 
                                count_N2, targets_N3, out_N3, j_N3, count_N3, 
                                targets_N4, out_N4, j_N4, count_N4 >>

collect_vote_N1 == /\ pc[1] = "collect_vote_N1"
                   /\ IF count_N1 < 2
                         THEN /\ \E n \in Nodes \ {1}:
                                   /\ Len(q[<<n, 1>>]) > 0
                                   /\ Head(q[<<n, 1>>]) = "VOTE"
                                   /\ q' = [q EXCEPT ![<<n, 1>>] = Tail(q[<<n, 1>>])]
                              /\ count_N1' = count_N1 + 1
                              /\ pc' = [pc EXCEPT ![1] = "collect_vote_N1"]
                         ELSE /\ pc' = [pc EXCEPT ![1] = "Done"]
                              /\ UNCHANGED << q, count_N1 >>
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, targets_N2, 
                                   out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                   j_N3, count_N3, targets_N4, out_N4, j_N4, 
                                   count_N4 >>

vote_fallback_N1 == /\ pc[1] = "vote_fallback_N1"
                    /\ \E n \in Nodes \ {1}:
                         /\ Len(q[<<n, 1>>]) > 0
                         /\ Head(q[<<n, 1>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 1>>] = Tail(q[<<n, 1>>])]
                    /\ pc' = [pc EXCEPT ![1] = "fallback_loop_N1"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_loop_N1 == /\ pc[1] = "fallback_loop_N1"
                    /\ \E n \in Nodes \ {1}:
                         /\ Len(q[<<n, 1>>]) > 0
                         /\ Head(q[<<n, 1>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 1>>] = Tail(q[<<n, 1>>])]
                    /\ pc' = [pc EXCEPT ![1] = "fallback_broadcast_N1"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_broadcast_N1 == /\ pc[1] = "fallback_broadcast_N1"
                         /\ targets_N1' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 1)
                         /\ j_N1' = 1
                         /\ pc' = [pc EXCEPT ![1] = "fallback_send_N1"]
                         /\ UNCHANGED << q, out_N1, count_N1, targets_N2, 
                                         out_N2, j_N2, count_N2, targets_N3, 
                                         out_N3, j_N3, count_N3, targets_N4, 
                                         out_N4, j_N4, count_N4 >>

fallback_send_N1 == /\ pc[1] = "fallback_send_N1"
                    /\ IF j_N1 <= Len(targets_N1)
                          THEN /\ Len(q[<<1, (targets_N1[j_N1])>>]) < K
                               /\ q' = [q EXCEPT ![<<1, (targets_N1[j_N1])>>] = Append(q[<<1, (targets_N1[j_N1])>>], "VOTE")]
                               /\ j_N1' = j_N1 + 1
                               /\ pc' = [pc EXCEPT ![1] = "fallback_send_N1"]
                          ELSE /\ TRUE
                               /\ pc' = [pc EXCEPT ![1] = "fallback_loop_N1"]
                               /\ UNCHANGED << q, j_N1 >>
                    /\ UNCHANGED << targets_N1, out_N1, count_N1, targets_N2, 
                                    out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                    j_N3, count_N3, targets_N4, out_N4, j_N4, 
                                    count_N4 >>

Node_N1 == start_N1 \/ send_init_N1 \/ choose_path_N1 \/ echo_phase_N1
              \/ collect_echo_N1 \/ broadcast_vote_N1 \/ send_vote_N1
              \/ collect_vote_N1 \/ vote_fallback_N1 \/ fallback_loop_N1
              \/ fallback_broadcast_N1 \/ fallback_send_N1

start_N2 == /\ pc[2] = "start_N2"
            /\ TRUE
            /\ pc' = [pc EXCEPT ![2] = "choose_path_N2"]
            /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                            out_N2, j_N2, count_N2, targets_N3, out_N3, j_N3, 
                            count_N3, targets_N4, out_N4, j_N4, count_N4 >>

choose_path_N2 == /\ pc[2] = "choose_path_N2"
                  /\ \/ /\ TRUE
                        /\ pc' = [pc EXCEPT ![2] = "receive_init_N2"]
                     \/ /\ pc' = [pc EXCEPT ![2] = "vote_fallback_N2"]
                  /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                  targets_N2, out_N2, j_N2, count_N2, 
                                  targets_N3, out_N3, j_N3, count_N3, 
                                  targets_N4, out_N4, j_N4, count_N4 >>

receive_init_N2 == /\ pc[2] = "receive_init_N2"
                   /\ Len(q[<<1, 2>>]) > 0
                   /\ Head(q[<<1, 2>>]) = "INIT"
                   /\ q' = [q EXCEPT ![<<1, 2>>] = Tail(q[<<1, 2>>])]
                   /\ out_N2' = "ECHO"
                   /\ pc' = [pc EXCEPT ![2] = "broadcast_echo_N2"]
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, j_N2, count_N2, targets_N3, 
                                   out_N3, j_N3, count_N3, targets_N4, out_N4, 
                                   j_N4, count_N4 >>

broadcast_echo_N2 == /\ pc[2] = "broadcast_echo_N2"
                     /\ targets_N2' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 2)
                     /\ j_N2' = 1
                     /\ pc' = [pc EXCEPT ![2] = "send_echo_N2"]
                     /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                     out_N2, count_N2, targets_N3, out_N3, 
                                     j_N3, count_N3, targets_N4, out_N4, j_N4, 
                                     count_N4 >>

send_echo_N2 == /\ pc[2] = "send_echo_N2"
                /\ IF j_N2 <= Len(targets_N2)
                      THEN /\ Len(q[<<2, (targets_N2[j_N2])>>]) < K
                           /\ q' = [q EXCEPT ![<<2, (targets_N2[j_N2])>>] = Append(q[<<2, (targets_N2[j_N2])>>], out_N2)]
                           /\ j_N2' = j_N2 + 1
                           /\ pc' = [pc EXCEPT ![2] = "send_echo_N2"]
                      ELSE /\ pc' = [pc EXCEPT ![2] = "echo_phase_N2"]
                           /\ UNCHANGED << q, j_N2 >>
                /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                                out_N2, count_N2, targets_N3, out_N3, j_N3, 
                                count_N3, targets_N4, out_N4, j_N4, count_N4 >>

echo_phase_N2 == /\ pc[2] = "echo_phase_N2"
                 /\ count_N2' = 0
                 /\ pc' = [pc EXCEPT ![2] = "collect_echo_N2"]
                 /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                 targets_N2, out_N2, j_N2, targets_N3, out_N3, 
                                 j_N3, count_N3, targets_N4, out_N4, j_N4, 
                                 count_N4 >>

collect_echo_N2 == /\ pc[2] = "collect_echo_N2"
                   /\ IF count_N2 < 2
                         THEN /\ \E n \in Nodes \ {2}:
                                   /\ Len(q[<<n, 2>>]) > 0
                                   /\ Head(q[<<n, 2>>]) = "ECHO"
                                   /\ q' = [q EXCEPT ![<<n, 2>>] = Tail(q[<<n, 2>>])]
                              /\ count_N2' = count_N2 + 1
                              /\ pc' = [pc EXCEPT ![2] = "collect_echo_N2"]
                              /\ UNCHANGED out_N2
                         ELSE /\ out_N2' = "VOTE"
                              /\ pc' = [pc EXCEPT ![2] = "broadcast_vote_N2"]
                              /\ UNCHANGED << q, count_N2 >>
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, j_N2, targets_N3, out_N3, j_N3, 
                                   count_N3, targets_N4, out_N4, j_N4, 
                                   count_N4 >>

broadcast_vote_N2 == /\ pc[2] = "broadcast_vote_N2"
                     /\ targets_N2' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 2)
                     /\ j_N2' = 1
                     /\ pc' = [pc EXCEPT ![2] = "send_vote_N2"]
                     /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                     out_N2, count_N2, targets_N3, out_N3, 
                                     j_N3, count_N3, targets_N4, out_N4, j_N4, 
                                     count_N4 >>

send_vote_N2 == /\ pc[2] = "send_vote_N2"
                /\ IF j_N2 <= Len(targets_N2)
                      THEN /\ Len(q[<<2, (targets_N2[j_N2])>>]) < K
                           /\ q' = [q EXCEPT ![<<2, (targets_N2[j_N2])>>] = Append(q[<<2, (targets_N2[j_N2])>>], out_N2)]
                           /\ j_N2' = j_N2 + 1
                           /\ pc' = [pc EXCEPT ![2] = "send_vote_N2"]
                           /\ UNCHANGED count_N2
                      ELSE /\ count_N2' = 0
                           /\ pc' = [pc EXCEPT ![2] = "collect_vote_N2"]
                           /\ UNCHANGED << q, j_N2 >>
                /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                                out_N2, targets_N3, out_N3, j_N3, count_N3, 
                                targets_N4, out_N4, j_N4, count_N4 >>

collect_vote_N2 == /\ pc[2] = "collect_vote_N2"
                   /\ IF count_N2 < 2
                         THEN /\ \E n \in Nodes \ {2}:
                                   /\ Len(q[<<n, 2>>]) > 0
                                   /\ Head(q[<<n, 2>>]) = "VOTE"
                                   /\ q' = [q EXCEPT ![<<n, 2>>] = Tail(q[<<n, 2>>])]
                              /\ count_N2' = count_N2 + 1
                              /\ pc' = [pc EXCEPT ![2] = "collect_vote_N2"]
                         ELSE /\ pc' = [pc EXCEPT ![2] = "Done"]
                              /\ UNCHANGED << q, count_N2 >>
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, out_N2, j_N2, targets_N3, 
                                   out_N3, j_N3, count_N3, targets_N4, out_N4, 
                                   j_N4, count_N4 >>

vote_fallback_N2 == /\ pc[2] = "vote_fallback_N2"
                    /\ \E n \in Nodes \ {2}:
                         /\ Len(q[<<n, 2>>]) > 0
                         /\ Head(q[<<n, 2>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 2>>] = Tail(q[<<n, 2>>])]
                    /\ pc' = [pc EXCEPT ![2] = "fallback_loop_N2"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_loop_N2 == /\ pc[2] = "fallback_loop_N2"
                    /\ \E n \in Nodes \ {2}:
                         /\ Len(q[<<n, 2>>]) > 0
                         /\ Head(q[<<n, 2>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 2>>] = Tail(q[<<n, 2>>])]
                    /\ pc' = [pc EXCEPT ![2] = "fallback_broadcast_N2"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_broadcast_N2 == /\ pc[2] = "fallback_broadcast_N2"
                         /\ targets_N2' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 2)
                         /\ j_N2' = 1
                         /\ pc' = [pc EXCEPT ![2] = "fallback_send_N2"]
                         /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                         out_N2, count_N2, targets_N3, out_N3, 
                                         j_N3, count_N3, targets_N4, out_N4, 
                                         j_N4, count_N4 >>

fallback_send_N2 == /\ pc[2] = "fallback_send_N2"
                    /\ IF j_N2 <= Len(targets_N2)
                          THEN /\ Len(q[<<2, (targets_N2[j_N2])>>]) < K
                               /\ q' = [q EXCEPT ![<<2, (targets_N2[j_N2])>>] = Append(q[<<2, (targets_N2[j_N2])>>], "VOTE")]
                               /\ j_N2' = j_N2 + 1
                               /\ pc' = [pc EXCEPT ![2] = "fallback_send_N2"]
                          ELSE /\ pc' = [pc EXCEPT ![2] = "Done"]
                               /\ UNCHANGED << q, j_N2 >>
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, count_N2, targets_N3, 
                                    out_N3, j_N3, count_N3, targets_N4, out_N4, 
                                    j_N4, count_N4 >>

Node_N2 == start_N2 \/ choose_path_N2 \/ receive_init_N2
              \/ broadcast_echo_N2 \/ send_echo_N2 \/ echo_phase_N2
              \/ collect_echo_N2 \/ broadcast_vote_N2 \/ send_vote_N2
              \/ collect_vote_N2 \/ vote_fallback_N2 \/ fallback_loop_N2
              \/ fallback_broadcast_N2 \/ fallback_send_N2

start_N3 == /\ pc[3] = "start_N3"
            /\ TRUE
            /\ pc' = [pc EXCEPT ![3] = "choose_path_N3"]
            /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                            out_N2, j_N2, count_N2, targets_N3, out_N3, j_N3, 
                            count_N3, targets_N4, out_N4, j_N4, count_N4 >>

choose_path_N3 == /\ pc[3] = "choose_path_N3"
                  /\ \/ /\ TRUE
                        /\ pc' = [pc EXCEPT ![3] = "receive_init_N3"]
                     \/ /\ pc' = [pc EXCEPT ![3] = "vote_fallback_N3"]
                  /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                  targets_N2, out_N2, j_N2, count_N2, 
                                  targets_N3, out_N3, j_N3, count_N3, 
                                  targets_N4, out_N4, j_N4, count_N4 >>

receive_init_N3 == /\ pc[3] = "receive_init_N3"
                   /\ Len(q[<<1, 3>>]) > 0
                   /\ Head(q[<<1, 3>>]) = "INIT"
                   /\ q' = [q EXCEPT ![<<1, 3>>] = Tail(q[<<1, 3>>])]
                   /\ out_N3' = "ECHO"
                   /\ pc' = [pc EXCEPT ![3] = "broadcast_echo_N3"]
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, out_N2, j_N2, count_N2, 
                                   targets_N3, j_N3, count_N3, targets_N4, 
                                   out_N4, j_N4, count_N4 >>

broadcast_echo_N3 == /\ pc[3] = "broadcast_echo_N3"
                     /\ targets_N3' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 3)
                     /\ j_N3' = 1
                     /\ pc' = [pc EXCEPT ![3] = "send_echo_N3"]
                     /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                     targets_N2, out_N2, j_N2, count_N2, 
                                     out_N3, count_N3, targets_N4, out_N4, 
                                     j_N4, count_N4 >>

send_echo_N3 == /\ pc[3] = "send_echo_N3"
                /\ IF j_N3 <= Len(targets_N3)
                      THEN /\ Len(q[<<3, (targets_N3[j_N3])>>]) < K
                           /\ q' = [q EXCEPT ![<<3, (targets_N3[j_N3])>>] = Append(q[<<3, (targets_N3[j_N3])>>], out_N3)]
                           /\ j_N3' = j_N3 + 1
                           /\ pc' = [pc EXCEPT ![3] = "send_echo_N3"]
                      ELSE /\ pc' = [pc EXCEPT ![3] = "echo_phase_N3"]
                           /\ UNCHANGED << q, j_N3 >>
                /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                                out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                count_N3, targets_N4, out_N4, j_N4, count_N4 >>

echo_phase_N3 == /\ pc[3] = "echo_phase_N3"
                 /\ count_N3' = 0
                 /\ pc' = [pc EXCEPT ![3] = "collect_echo_N3"]
                 /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                 targets_N2, out_N2, j_N2, count_N2, 
                                 targets_N3, out_N3, j_N3, targets_N4, out_N4, 
                                 j_N4, count_N4 >>

collect_echo_N3 == /\ pc[3] = "collect_echo_N3"
                   /\ IF count_N3 < 2
                         THEN /\ \E n \in Nodes \ {3}:
                                   /\ Len(q[<<n, 3>>]) > 0
                                   /\ Head(q[<<n, 3>>]) = "ECHO"
                                   /\ q' = [q EXCEPT ![<<n, 3>>] = Tail(q[<<n, 3>>])]
                              /\ count_N3' = count_N3 + 1
                              /\ pc' = [pc EXCEPT ![3] = "collect_echo_N3"]
                              /\ UNCHANGED out_N3
                         ELSE /\ out_N3' = "VOTE"
                              /\ pc' = [pc EXCEPT ![3] = "broadcast_vote_N3"]
                              /\ UNCHANGED << q, count_N3 >>
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, out_N2, j_N2, count_N2, 
                                   targets_N3, j_N3, targets_N4, out_N4, j_N4, 
                                   count_N4 >>

broadcast_vote_N3 == /\ pc[3] = "broadcast_vote_N3"
                     /\ targets_N3' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 3)
                     /\ j_N3' = 1
                     /\ pc' = [pc EXCEPT ![3] = "send_vote_N3"]
                     /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                     targets_N2, out_N2, j_N2, count_N2, 
                                     out_N3, count_N3, targets_N4, out_N4, 
                                     j_N4, count_N4 >>

send_vote_N3 == /\ pc[3] = "send_vote_N3"
                /\ IF j_N3 <= Len(targets_N3)
                      THEN /\ Len(q[<<3, (targets_N3[j_N3])>>]) < K
                           /\ q' = [q EXCEPT ![<<3, (targets_N3[j_N3])>>] = Append(q[<<3, (targets_N3[j_N3])>>], out_N3)]
                           /\ j_N3' = j_N3 + 1
                           /\ pc' = [pc EXCEPT ![3] = "send_vote_N3"]
                           /\ UNCHANGED count_N3
                      ELSE /\ count_N3' = 0
                           /\ pc' = [pc EXCEPT ![3] = "collect_vote_N3"]
                           /\ UNCHANGED << q, j_N3 >>
                /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                                out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                targets_N4, out_N4, j_N4, count_N4 >>

collect_vote_N3 == /\ pc[3] = "collect_vote_N3"
                   /\ IF count_N3 < 2
                         THEN /\ \E n \in Nodes \ {3}:
                                   /\ Len(q[<<n, 3>>]) > 0
                                   /\ Head(q[<<n, 3>>]) = "VOTE"
                                   /\ q' = [q EXCEPT ![<<n, 3>>] = Tail(q[<<n, 3>>])]
                              /\ count_N3' = count_N3 + 1
                              /\ pc' = [pc EXCEPT ![3] = "collect_vote_N3"]
                         ELSE /\ pc' = [pc EXCEPT ![3] = "Done"]
                              /\ UNCHANGED << q, count_N3 >>
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, out_N2, j_N2, count_N2, 
                                   targets_N3, out_N3, j_N3, targets_N4, 
                                   out_N4, j_N4, count_N4 >>

vote_fallback_N3 == /\ pc[3] = "vote_fallback_N3"
                    /\ \E n \in Nodes \ {3}:
                         /\ Len(q[<<n, 3>>]) > 0
                         /\ Head(q[<<n, 3>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 3>>] = Tail(q[<<n, 3>>])]
                    /\ pc' = [pc EXCEPT ![3] = "fallback_loop_N3"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_loop_N3 == /\ pc[3] = "fallback_loop_N3"
                    /\ \E n \in Nodes \ {3}:
                         /\ Len(q[<<n, 3>>]) > 0
                         /\ Head(q[<<n, 3>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 3>>] = Tail(q[<<n, 3>>])]
                    /\ pc' = [pc EXCEPT ![3] = "fallback_broadcast_N3"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_broadcast_N3 == /\ pc[3] = "fallback_broadcast_N3"
                         /\ targets_N3' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 3)
                         /\ j_N3' = 1
                         /\ pc' = [pc EXCEPT ![3] = "fallback_send_N3"]
                         /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                         targets_N2, out_N2, j_N2, count_N2, 
                                         out_N3, count_N3, targets_N4, out_N4, 
                                         j_N4, count_N4 >>

fallback_send_N3 == /\ pc[3] = "fallback_send_N3"
                    /\ IF j_N3 <= Len(targets_N3)
                          THEN /\ Len(q[<<3, (targets_N3[j_N3])>>]) < K
                               /\ q' = [q EXCEPT ![<<3, (targets_N3[j_N3])>>] = Append(q[<<3, (targets_N3[j_N3])>>], "VOTE")]
                               /\ j_N3' = j_N3 + 1
                               /\ pc' = [pc EXCEPT ![3] = "fallback_send_N3"]
                          ELSE /\ pc' = [pc EXCEPT ![3] = "Done"]
                               /\ UNCHANGED << q, j_N3 >>
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, count_N3, targets_N4, 
                                    out_N4, j_N4, count_N4 >>

Node_N3 == start_N3 \/ choose_path_N3 \/ receive_init_N3
              \/ broadcast_echo_N3 \/ send_echo_N3 \/ echo_phase_N3
              \/ collect_echo_N3 \/ broadcast_vote_N3 \/ send_vote_N3
              \/ collect_vote_N3 \/ vote_fallback_N3 \/ fallback_loop_N3
              \/ fallback_broadcast_N3 \/ fallback_send_N3

start_N4 == /\ pc[4] = "start_N4"
            /\ TRUE
            /\ pc' = [pc EXCEPT ![4] = "choose_path_N4"]
            /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                            out_N2, j_N2, count_N2, targets_N3, out_N3, j_N3, 
                            count_N3, targets_N4, out_N4, j_N4, count_N4 >>

choose_path_N4 == /\ pc[4] = "choose_path_N4"
                  /\ \/ /\ TRUE
                        /\ pc' = [pc EXCEPT ![4] = "receive_init_N4"]
                     \/ /\ pc' = [pc EXCEPT ![4] = "vote_fallback_N4"]
                  /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                  targets_N2, out_N2, j_N2, count_N2, 
                                  targets_N3, out_N3, j_N3, count_N3, 
                                  targets_N4, out_N4, j_N4, count_N4 >>

receive_init_N4 == /\ pc[4] = "receive_init_N4"
                   /\ Len(q[<<1, 4>>]) > 0
                   /\ Head(q[<<1, 4>>]) = "INIT"
                   /\ q' = [q EXCEPT ![<<1, 4>>] = Tail(q[<<1, 4>>])]
                   /\ out_N4' = "ECHO"
                   /\ pc' = [pc EXCEPT ![4] = "broadcast_echo_N4"]
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, out_N2, j_N2, count_N2, 
                                   targets_N3, out_N3, j_N3, count_N3, 
                                   targets_N4, j_N4, count_N4 >>

broadcast_echo_N4 == /\ pc[4] = "broadcast_echo_N4"
                     /\ targets_N4' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 4)
                     /\ j_N4' = 1
                     /\ pc' = [pc EXCEPT ![4] = "send_echo_N4"]
                     /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                     targets_N2, out_N2, j_N2, count_N2, 
                                     targets_N3, out_N3, j_N3, count_N3, 
                                     out_N4, count_N4 >>

send_echo_N4 == /\ pc[4] = "send_echo_N4"
                /\ IF j_N4 <= Len(targets_N4)
                      THEN /\ Len(q[<<4, (targets_N4[j_N4])>>]) < K
                           /\ q' = [q EXCEPT ![<<4, (targets_N4[j_N4])>>] = Append(q[<<4, (targets_N4[j_N4])>>], out_N4)]
                           /\ j_N4' = j_N4 + 1
                           /\ pc' = [pc EXCEPT ![4] = "send_echo_N4"]
                      ELSE /\ pc' = [pc EXCEPT ![4] = "echo_phase_N4"]
                           /\ UNCHANGED << q, j_N4 >>
                /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                                out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                j_N3, count_N3, targets_N4, out_N4, count_N4 >>

echo_phase_N4 == /\ pc[4] = "echo_phase_N4"
                 /\ count_N4' = 0
                 /\ pc' = [pc EXCEPT ![4] = "collect_echo_N4"]
                 /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                 targets_N2, out_N2, j_N2, count_N2, 
                                 targets_N3, out_N3, j_N3, count_N3, 
                                 targets_N4, out_N4, j_N4 >>

collect_echo_N4 == /\ pc[4] = "collect_echo_N4"
                   /\ IF count_N4 < 2
                         THEN /\ \E n \in Nodes \ {4}:
                                   /\ Len(q[<<n, 4>>]) > 0
                                   /\ Head(q[<<n, 4>>]) = "ECHO"
                                   /\ q' = [q EXCEPT ![<<n, 4>>] = Tail(q[<<n, 4>>])]
                              /\ count_N4' = count_N4 + 1
                              /\ pc' = [pc EXCEPT ![4] = "collect_echo_N4"]
                              /\ UNCHANGED out_N4
                         ELSE /\ out_N4' = "VOTE"
                              /\ pc' = [pc EXCEPT ![4] = "broadcast_vote_N4"]
                              /\ UNCHANGED << q, count_N4 >>
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, out_N2, j_N2, count_N2, 
                                   targets_N3, out_N3, j_N3, count_N3, 
                                   targets_N4, j_N4 >>

broadcast_vote_N4 == /\ pc[4] = "broadcast_vote_N4"
                     /\ targets_N4' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 4)
                     /\ j_N4' = 1
                     /\ pc' = [pc EXCEPT ![4] = "send_vote_N4"]
                     /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                     targets_N2, out_N2, j_N2, count_N2, 
                                     targets_N3, out_N3, j_N3, count_N3, 
                                     out_N4, count_N4 >>

send_vote_N4 == /\ pc[4] = "send_vote_N4"
                /\ IF j_N4 <= Len(targets_N4)
                      THEN /\ Len(q[<<4, (targets_N4[j_N4])>>]) < K
                           /\ q' = [q EXCEPT ![<<4, (targets_N4[j_N4])>>] = Append(q[<<4, (targets_N4[j_N4])>>], out_N4)]
                           /\ j_N4' = j_N4 + 1
                           /\ pc' = [pc EXCEPT ![4] = "send_vote_N4"]
                           /\ UNCHANGED count_N4
                      ELSE /\ count_N4' = 0
                           /\ pc' = [pc EXCEPT ![4] = "collect_vote_N4"]
                           /\ UNCHANGED << q, j_N4 >>
                /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, targets_N2, 
                                out_N2, j_N2, count_N2, targets_N3, out_N3, 
                                j_N3, count_N3, targets_N4, out_N4 >>

collect_vote_N4 == /\ pc[4] = "collect_vote_N4"
                   /\ IF count_N4 < 2
                         THEN /\ \E n \in Nodes \ {4}:
                                   /\ Len(q[<<n, 4>>]) > 0
                                   /\ Head(q[<<n, 4>>]) = "VOTE"
                                   /\ q' = [q EXCEPT ![<<n, 4>>] = Tail(q[<<n, 4>>])]
                              /\ count_N4' = count_N4 + 1
                              /\ pc' = [pc EXCEPT ![4] = "collect_vote_N4"]
                         ELSE /\ pc' = [pc EXCEPT ![4] = "Done"]
                              /\ UNCHANGED << q, count_N4 >>
                   /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                   targets_N2, out_N2, j_N2, count_N2, 
                                   targets_N3, out_N3, j_N3, count_N3, 
                                   targets_N4, out_N4, j_N4 >>

vote_fallback_N4 == /\ pc[4] = "vote_fallback_N4"
                    /\ \E n \in Nodes \ {4}:
                         /\ Len(q[<<n, 4>>]) > 0
                         /\ Head(q[<<n, 4>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 4>>] = Tail(q[<<n, 4>>])]
                    /\ pc' = [pc EXCEPT ![4] = "fallback_loop_N4"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_loop_N4 == /\ pc[4] = "fallback_loop_N4"
                    /\ \E n \in Nodes \ {4}:
                         /\ Len(q[<<n, 4>>]) > 0
                         /\ Head(q[<<n, 4>>]) = "VOTE"
                         /\ q' = [q EXCEPT ![<<n, 4>>] = Tail(q[<<n, 4>>])]
                    /\ pc' = [pc EXCEPT ![4] = "fallback_broadcast_N4"]
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, j_N4, count_N4 >>

fallback_broadcast_N4 == /\ pc[4] = "fallback_broadcast_N4"
                         /\ targets_N4' = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # 4)
                         /\ j_N4' = 1
                         /\ pc' = [pc EXCEPT ![4] = "fallback_send_N4"]
                         /\ UNCHANGED << q, targets_N1, out_N1, j_N1, count_N1, 
                                         targets_N2, out_N2, j_N2, count_N2, 
                                         targets_N3, out_N3, j_N3, count_N3, 
                                         out_N4, count_N4 >>

fallback_send_N4 == /\ pc[4] = "fallback_send_N4"
                    /\ IF j_N4 <= Len(targets_N4)
                          THEN /\ Len(q[<<4, (targets_N4[j_N4])>>]) < K
                               /\ q' = [q EXCEPT ![<<4, (targets_N4[j_N4])>>] = Append(q[<<4, (targets_N4[j_N4])>>], "VOTE")]
                               /\ j_N4' = j_N4 + 1
                               /\ pc' = [pc EXCEPT ![4] = "fallback_send_N4"]
                          ELSE /\ pc' = [pc EXCEPT ![4] = "Done"]
                               /\ UNCHANGED << q, j_N4 >>
                    /\ UNCHANGED << targets_N1, out_N1, j_N1, count_N1, 
                                    targets_N2, out_N2, j_N2, count_N2, 
                                    targets_N3, out_N3, j_N3, count_N3, 
                                    targets_N4, out_N4, count_N4 >>

Node_N4 == start_N4 \/ choose_path_N4 \/ receive_init_N4
              \/ broadcast_echo_N4 \/ send_echo_N4 \/ echo_phase_N4
              \/ collect_echo_N4 \/ broadcast_vote_N4 \/ send_vote_N4
              \/ collect_vote_N4 \/ vote_fallback_N4 \/ fallback_loop_N4
              \/ fallback_broadcast_N4 \/ fallback_send_N4

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Node_N1 \/ Node_N2 \/ Node_N3 \/ Node_N4
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ WF_vars(Node_N1)
        /\ WF_vars(Node_N2)
        /\ WF_vars(Node_N3)
        /\ WF_vars(Node_N4)

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

Agreement == (pc[1] = "Done") ~> (\A n \in {2,3,4}: pc[n] = "Done")
=============================================================================
