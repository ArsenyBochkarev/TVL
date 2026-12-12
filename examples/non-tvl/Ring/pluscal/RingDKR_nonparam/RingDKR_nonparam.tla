---------------- MODULE RingDKR_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..4
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 4 THEN 1 ELSE n + 1
Pred(n) == IF n = 1 THEN 4 ELSE n - 1

(* --algorithm RingDKR_nonparam {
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

  fair process (Participant_N1 = 1)
  variables msg_N1 = <<"", 0>>, first_N1 = 0;
  {
  initial_send_N1:
    Send(1, Succ(1), <<"One", 1>>);
  active_N1:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(1, Pred(1), m);
        msg_N1 := m;
      };
    classify_N1:
      if (msg_N1[1] = "Win") {
        if (msg_N1[2] = 1) {
        active_me_N1:
          Send(1, Succ(1), msg_N1);
          goto relay_N1;
        } else {
        active_other_N1:
          Send(1, Succ(1), msg_N1);
          goto relay_N1;
        };
      } else {
        if (msg_N1[2] = 1) {
        elected_me_N1:
          Send(1, Succ(1), <<"Win", 1>>);
          goto relay_N1;
        } else {
          first_N1 := msg_N1[2];
        forward_first_N1:
          Send(1, Succ(1), <<"Two", first_N1>>);
        second_receive_N1:
          with (n \in Nodes) {
            Receive(1, Pred(1), <<"Two", n>>);
            msg_N1 := <<"Two", n>>;
          };
        compare_N1:
          if (first_N1 > 1 /\ msg_N1[2] < first_N1) {
          new_candidate_N1:
            Send(1, Succ(1), <<"One", first_N1>>);
            if (first_N1 = 4) {
            await_maximum_N1:
              Receive(1, Pred(1), <<"One", 4>>);
            announce_maximum_N1:
              Send(1, Succ(1), <<"Win", 4>>);
              goto relay_N1;
            };
          } else {
            goto relay_N1;
          };
        };
      };
    };
  relay_N1:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(1, Pred(1), m);
        msg_N1 := m;
      };
    relay_classify_N1:
      if (msg_N1[1] = "Win" /\ msg_N1[2] = 1) {
      relay_me_N1:
        Send(1, Succ(1), msg_N1);
        goto Done;
      } else {
      relay_forward_N1:
        Send(1, Succ(1), msg_N1);
        if (msg_N1[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N2 = 2)
  variables msg_N2 = <<"", 0>>, first_N2 = 0;
  {
  initial_send_N2:
    Send(2, Succ(2), <<"One", 2>>);
  active_N2:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(2, Pred(2), m);
        msg_N2 := m;
      };
    classify_N2:
      if (msg_N2[1] = "Win") {
        if (msg_N2[2] = 2) {
        active_me_N2:
          Send(2, Succ(2), msg_N2);
          goto relay_N2;
        } else {
        active_other_N2:
          Send(2, Succ(2), msg_N2);
          goto relay_N2;
        };
      } else {
        if (msg_N2[2] = 2) {
        elected_me_N2:
          Send(2, Succ(2), <<"Win", 2>>);
          goto relay_N2;
        } else {
          first_N2 := msg_N2[2];
        forward_first_N2:
          Send(2, Succ(2), <<"Two", first_N2>>);
        second_receive_N2:
          with (n \in Nodes) {
            Receive(2, Pred(2), <<"Two", n>>);
            msg_N2 := <<"Two", n>>;
          };
        compare_N2:
          if (first_N2 > 2 /\ msg_N2[2] < first_N2) {
          new_candidate_N2:
            Send(2, Succ(2), <<"One", first_N2>>);
            if (first_N2 = 4) {
            await_maximum_N2:
              Receive(2, Pred(2), <<"One", 4>>);
            announce_maximum_N2:
              Send(2, Succ(2), <<"Win", 4>>);
              goto relay_N2;
            };
          } else {
            goto relay_N2;
          };
        };
      };
    };
  relay_N2:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(2, Pred(2), m);
        msg_N2 := m;
      };
    relay_classify_N2:
      if (msg_N2[1] = "Win" /\ msg_N2[2] = 2) {
      relay_me_N2:
        Send(2, Succ(2), msg_N2);
        goto Done;
      } else {
      relay_forward_N2:
        Send(2, Succ(2), msg_N2);
        if (msg_N2[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N3 = 3)
  variables msg_N3 = <<"", 0>>, first_N3 = 0;
  {
  initial_send_N3:
    Send(3, Succ(3), <<"One", 3>>);
  active_N3:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(3, Pred(3), m);
        msg_N3 := m;
      };
    classify_N3:
      if (msg_N3[1] = "Win") {
        if (msg_N3[2] = 3) {
        active_me_N3:
          Send(3, Succ(3), msg_N3);
          goto relay_N3;
        } else {
        active_other_N3:
          Send(3, Succ(3), msg_N3);
          goto relay_N3;
        };
      } else {
        if (msg_N3[2] = 3) {
        elected_me_N3:
          Send(3, Succ(3), <<"Win", 3>>);
          goto relay_N3;
        } else {
          first_N3 := msg_N3[2];
        forward_first_N3:
          Send(3, Succ(3), <<"Two", first_N3>>);
        second_receive_N3:
          with (n \in Nodes) {
            Receive(3, Pred(3), <<"Two", n>>);
            msg_N3 := <<"Two", n>>;
          };
        compare_N3:
          if (first_N3 > 3 /\ msg_N3[2] < first_N3) {
          new_candidate_N3:
            Send(3, Succ(3), <<"One", first_N3>>);
            if (first_N3 = 4) {
            await_maximum_N3:
              Receive(3, Pred(3), <<"One", 4>>);
            announce_maximum_N3:
              Send(3, Succ(3), <<"Win", 4>>);
              goto relay_N3;
            };
          } else {
            goto relay_N3;
          };
        };
      };
    };
  relay_N3:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(3, Pred(3), m);
        msg_N3 := m;
      };
    relay_classify_N3:
      if (msg_N3[1] = "Win" /\ msg_N3[2] = 3) {
      relay_me_N3:
        Send(3, Succ(3), msg_N3);
        goto Done;
      } else {
      relay_forward_N3:
        Send(3, Succ(3), msg_N3);
        if (msg_N3[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N4 = 4)
  variables msg_N4 = <<"", 0>>, first_N4 = 0;
  {
  initial_send_N4:
    Send(4, Succ(4), <<"One", 4>>);
  active_N4:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(4, Pred(4), m);
        msg_N4 := m;
      };
    classify_N4:
      if (msg_N4[1] = "Win") {
        if (msg_N4[2] = 4) {
        active_me_N4:
          Send(4, Succ(4), msg_N4);
          goto relay_N4;
        } else {
        active_other_N4:
          Send(4, Succ(4), msg_N4);
          goto relay_N4;
        };
      } else {
        if (msg_N4[2] = 4) {
        elected_me_N4:
          Send(4, Succ(4), <<"Win", 4>>);
          goto relay_N4;
        } else {
          first_N4 := msg_N4[2];
        forward_first_N4:
          Send(4, Succ(4), <<"Two", first_N4>>);
        second_receive_N4:
          with (n \in Nodes) {
            Receive(4, Pred(4), <<"Two", n>>);
            msg_N4 := <<"Two", n>>;
          };
        compare_N4:
          if (first_N4 > 4 /\ msg_N4[2] < first_N4) {
          new_candidate_N4:
            Send(4, Succ(4), <<"One", first_N4>>);
            if (first_N4 = 4) {
            await_maximum_N4:
              Receive(4, Pred(4), <<"One", 4>>);
            announce_maximum_N4:
              Send(4, Succ(4), <<"Win", 4>>);
              goto relay_N4;
            };
          } else {
            goto relay_N4;
          };
        };
      };
    };
  relay_N4:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(4, Pred(4), m);
        msg_N4 := m;
      };
    relay_classify_N4:
      if (msg_N4[1] = "Win" /\ msg_N4[2] = 4) {
      relay_me_N4:
        Send(4, Succ(4), msg_N4);
        goto Done;
      } else {
      relay_forward_N4:
        Send(4, Succ(4), msg_N4);
        if (msg_N4[1] = "Win") { goto Done; };
      };
    };
  }

} *)
\* BEGIN TRANSLATION (chksum(pcal) = "a0cb2b1c" /\ chksum(tla) = "c07da3bb")
VARIABLES pc, q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, first_N3, msg_N4, 
          first_N4

vars == << pc, q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, first_N3, 
           msg_N4, first_N4 >>

ProcSet == {1} \cup {2} \cup {3} \cup {4}

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Participant_N1 *)
        /\ msg_N1 = <<"", 0>>
        /\ first_N1 = 0
        (* Process Participant_N2 *)
        /\ msg_N2 = <<"", 0>>
        /\ first_N2 = 0
        (* Process Participant_N3 *)
        /\ msg_N3 = <<"", 0>>
        /\ first_N3 = 0
        (* Process Participant_N4 *)
        /\ msg_N4 = <<"", 0>>
        /\ first_N4 = 0
        /\ pc = [self \in ProcSet |-> CASE self = 1 -> "initial_send_N1"
                                        [] self = 2 -> "initial_send_N2"
                                        [] self = 3 -> "initial_send_N3"
                                        [] self = 4 -> "initial_send_N4"]

initial_send_N1 == /\ pc[1] = "initial_send_N1"
                   /\ Len(q[<<1, (Succ(1))>>]) < K
                   /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], (<<"One", 1>>))]
                   /\ pc' = [pc EXCEPT ![1] = "active_N1"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

active_N1 == /\ pc[1] = "active_N1"
             /\ \E m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}:
                  /\ Len(q[<<(Pred(1)), 1>>]) > 0
                  /\ Head(q[<<(Pred(1)), 1>>]) = m
                  /\ q' = [q EXCEPT ![<<(Pred(1)), 1>>] = Tail(q[<<(Pred(1)), 1>>])]
                  /\ msg_N1' = m
             /\ pc' = [pc EXCEPT ![1] = "classify_N1"]
             /\ UNCHANGED << first_N1, msg_N2, first_N2, msg_N3, first_N3, 
                             msg_N4, first_N4 >>

classify_N1 == /\ pc[1] = "classify_N1"
               /\ IF msg_N1[1] = "Win"
                     THEN /\ IF msg_N1[2] = 1
                                THEN /\ pc' = [pc EXCEPT ![1] = "active_me_N1"]
                                ELSE /\ pc' = [pc EXCEPT ![1] = "active_other_N1"]
                          /\ UNCHANGED first_N1
                     ELSE /\ IF msg_N1[2] = 1
                                THEN /\ pc' = [pc EXCEPT ![1] = "elected_me_N1"]
                                     /\ UNCHANGED first_N1
                                ELSE /\ first_N1' = msg_N1[2]
                                     /\ pc' = [pc EXCEPT ![1] = "forward_first_N1"]
               /\ UNCHANGED << q, msg_N1, msg_N2, first_N2, msg_N3, first_N3, 
                               msg_N4, first_N4 >>

active_me_N1 == /\ pc[1] = "active_me_N1"
                /\ Len(q[<<1, (Succ(1))>>]) < K
                /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], msg_N1)]
                /\ pc' = [pc EXCEPT ![1] = "relay_N1"]
                /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                first_N3, msg_N4, first_N4 >>

active_other_N1 == /\ pc[1] = "active_other_N1"
                   /\ Len(q[<<1, (Succ(1))>>]) < K
                   /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], msg_N1)]
                   /\ pc' = [pc EXCEPT ![1] = "relay_N1"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

elected_me_N1 == /\ pc[1] = "elected_me_N1"
                 /\ Len(q[<<1, (Succ(1))>>]) < K
                 /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], (<<"Win", 1>>))]
                 /\ pc' = [pc EXCEPT ![1] = "relay_N1"]
                 /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                 first_N3, msg_N4, first_N4 >>

forward_first_N1 == /\ pc[1] = "forward_first_N1"
                    /\ Len(q[<<1, (Succ(1))>>]) < K
                    /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], (<<"Two", first_N1>>))]
                    /\ pc' = [pc EXCEPT ![1] = "second_receive_N1"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

second_receive_N1 == /\ pc[1] = "second_receive_N1"
                     /\ \E n \in Nodes:
                          /\ Len(q[<<(Pred(1)), 1>>]) > 0
                          /\ Head(q[<<(Pred(1)), 1>>]) = (<<"Two", n>>)
                          /\ q' = [q EXCEPT ![<<(Pred(1)), 1>>] = Tail(q[<<(Pred(1)), 1>>])]
                          /\ msg_N1' = <<"Two", n>>
                     /\ pc' = [pc EXCEPT ![1] = "compare_N1"]
                     /\ UNCHANGED << first_N1, msg_N2, first_N2, msg_N3, 
                                     first_N3, msg_N4, first_N4 >>

compare_N1 == /\ pc[1] = "compare_N1"
              /\ IF first_N1 > 1 /\ msg_N1[2] < first_N1
                    THEN /\ pc' = [pc EXCEPT ![1] = "new_candidate_N1"]
                    ELSE /\ pc' = [pc EXCEPT ![1] = "relay_N1"]
              /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                              first_N3, msg_N4, first_N4 >>

new_candidate_N1 == /\ pc[1] = "new_candidate_N1"
                    /\ Len(q[<<1, (Succ(1))>>]) < K
                    /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], (<<"One", first_N1>>))]
                    /\ IF first_N1 = 4
                          THEN /\ pc' = [pc EXCEPT ![1] = "await_maximum_N1"]
                          ELSE /\ pc' = [pc EXCEPT ![1] = "active_N1"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

await_maximum_N1 == /\ pc[1] = "await_maximum_N1"
                    /\ Len(q[<<(Pred(1)), 1>>]) > 0
                    /\ Head(q[<<(Pred(1)), 1>>]) = (<<"One", 4>>)
                    /\ q' = [q EXCEPT ![<<(Pred(1)), 1>>] = Tail(q[<<(Pred(1)), 1>>])]
                    /\ pc' = [pc EXCEPT ![1] = "announce_maximum_N1"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

announce_maximum_N1 == /\ pc[1] = "announce_maximum_N1"
                       /\ Len(q[<<1, (Succ(1))>>]) < K
                       /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], (<<"Win", 4>>))]
                       /\ pc' = [pc EXCEPT ![1] = "relay_N1"]
                       /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, 
                                       msg_N3, first_N3, msg_N4, first_N4 >>

relay_N1 == /\ pc[1] = "relay_N1"
            /\ \E m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}:
                 /\ Len(q[<<(Pred(1)), 1>>]) > 0
                 /\ Head(q[<<(Pred(1)), 1>>]) = m
                 /\ q' = [q EXCEPT ![<<(Pred(1)), 1>>] = Tail(q[<<(Pred(1)), 1>>])]
                 /\ msg_N1' = m
            /\ pc' = [pc EXCEPT ![1] = "relay_classify_N1"]
            /\ UNCHANGED << first_N1, msg_N2, first_N2, msg_N3, first_N3, 
                            msg_N4, first_N4 >>

relay_classify_N1 == /\ pc[1] = "relay_classify_N1"
                     /\ IF msg_N1[1] = "Win" /\ msg_N1[2] = 1
                           THEN /\ pc' = [pc EXCEPT ![1] = "relay_me_N1"]
                           ELSE /\ pc' = [pc EXCEPT ![1] = "relay_forward_N1"]
                     /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, 
                                     msg_N3, first_N3, msg_N4, first_N4 >>

relay_me_N1 == /\ pc[1] = "relay_me_N1"
               /\ Len(q[<<1, (Succ(1))>>]) < K
               /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], msg_N1)]
               /\ pc' = [pc EXCEPT ![1] = "Done"]
               /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                               first_N3, msg_N4, first_N4 >>

relay_forward_N1 == /\ pc[1] = "relay_forward_N1"
                    /\ Len(q[<<1, (Succ(1))>>]) < K
                    /\ q' = [q EXCEPT ![<<1, (Succ(1))>>] = Append(q[<<1, (Succ(1))>>], msg_N1)]
                    /\ IF msg_N1[1] = "Win"
                          THEN /\ pc' = [pc EXCEPT ![1] = "Done"]
                          ELSE /\ pc' = [pc EXCEPT ![1] = "relay_N1"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

Participant_N1 == initial_send_N1 \/ active_N1 \/ classify_N1
                     \/ active_me_N1 \/ active_other_N1 \/ elected_me_N1
                     \/ forward_first_N1 \/ second_receive_N1 \/ compare_N1
                     \/ new_candidate_N1 \/ await_maximum_N1
                     \/ announce_maximum_N1 \/ relay_N1
                     \/ relay_classify_N1 \/ relay_me_N1
                     \/ relay_forward_N1

initial_send_N2 == /\ pc[2] = "initial_send_N2"
                   /\ Len(q[<<2, (Succ(2))>>]) < K
                   /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], (<<"One", 2>>))]
                   /\ pc' = [pc EXCEPT ![2] = "active_N2"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

active_N2 == /\ pc[2] = "active_N2"
             /\ \E m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}:
                  /\ Len(q[<<(Pred(2)), 2>>]) > 0
                  /\ Head(q[<<(Pred(2)), 2>>]) = m
                  /\ q' = [q EXCEPT ![<<(Pred(2)), 2>>] = Tail(q[<<(Pred(2)), 2>>])]
                  /\ msg_N2' = m
             /\ pc' = [pc EXCEPT ![2] = "classify_N2"]
             /\ UNCHANGED << msg_N1, first_N1, first_N2, msg_N3, first_N3, 
                             msg_N4, first_N4 >>

classify_N2 == /\ pc[2] = "classify_N2"
               /\ IF msg_N2[1] = "Win"
                     THEN /\ IF msg_N2[2] = 2
                                THEN /\ pc' = [pc EXCEPT ![2] = "active_me_N2"]
                                ELSE /\ pc' = [pc EXCEPT ![2] = "active_other_N2"]
                          /\ UNCHANGED first_N2
                     ELSE /\ IF msg_N2[2] = 2
                                THEN /\ pc' = [pc EXCEPT ![2] = "elected_me_N2"]
                                     /\ UNCHANGED first_N2
                                ELSE /\ first_N2' = msg_N2[2]
                                     /\ pc' = [pc EXCEPT ![2] = "forward_first_N2"]
               /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, msg_N3, first_N3, 
                               msg_N4, first_N4 >>

active_me_N2 == /\ pc[2] = "active_me_N2"
                /\ Len(q[<<2, (Succ(2))>>]) < K
                /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], msg_N2)]
                /\ pc' = [pc EXCEPT ![2] = "relay_N2"]
                /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                first_N3, msg_N4, first_N4 >>

active_other_N2 == /\ pc[2] = "active_other_N2"
                   /\ Len(q[<<2, (Succ(2))>>]) < K
                   /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], msg_N2)]
                   /\ pc' = [pc EXCEPT ![2] = "relay_N2"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

elected_me_N2 == /\ pc[2] = "elected_me_N2"
                 /\ Len(q[<<2, (Succ(2))>>]) < K
                 /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], (<<"Win", 2>>))]
                 /\ pc' = [pc EXCEPT ![2] = "relay_N2"]
                 /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                 first_N3, msg_N4, first_N4 >>

forward_first_N2 == /\ pc[2] = "forward_first_N2"
                    /\ Len(q[<<2, (Succ(2))>>]) < K
                    /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], (<<"Two", first_N2>>))]
                    /\ pc' = [pc EXCEPT ![2] = "second_receive_N2"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

second_receive_N2 == /\ pc[2] = "second_receive_N2"
                     /\ \E n \in Nodes:
                          /\ Len(q[<<(Pred(2)), 2>>]) > 0
                          /\ Head(q[<<(Pred(2)), 2>>]) = (<<"Two", n>>)
                          /\ q' = [q EXCEPT ![<<(Pred(2)), 2>>] = Tail(q[<<(Pred(2)), 2>>])]
                          /\ msg_N2' = <<"Two", n>>
                     /\ pc' = [pc EXCEPT ![2] = "compare_N2"]
                     /\ UNCHANGED << msg_N1, first_N1, first_N2, msg_N3, 
                                     first_N3, msg_N4, first_N4 >>

compare_N2 == /\ pc[2] = "compare_N2"
              /\ IF first_N2 > 2 /\ msg_N2[2] < first_N2
                    THEN /\ pc' = [pc EXCEPT ![2] = "new_candidate_N2"]
                    ELSE /\ pc' = [pc EXCEPT ![2] = "relay_N2"]
              /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                              first_N3, msg_N4, first_N4 >>

new_candidate_N2 == /\ pc[2] = "new_candidate_N2"
                    /\ Len(q[<<2, (Succ(2))>>]) < K
                    /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], (<<"One", first_N2>>))]
                    /\ IF first_N2 = 4
                          THEN /\ pc' = [pc EXCEPT ![2] = "await_maximum_N2"]
                          ELSE /\ pc' = [pc EXCEPT ![2] = "active_N2"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

await_maximum_N2 == /\ pc[2] = "await_maximum_N2"
                    /\ Len(q[<<(Pred(2)), 2>>]) > 0
                    /\ Head(q[<<(Pred(2)), 2>>]) = (<<"One", 4>>)
                    /\ q' = [q EXCEPT ![<<(Pred(2)), 2>>] = Tail(q[<<(Pred(2)), 2>>])]
                    /\ pc' = [pc EXCEPT ![2] = "announce_maximum_N2"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

announce_maximum_N2 == /\ pc[2] = "announce_maximum_N2"
                       /\ Len(q[<<2, (Succ(2))>>]) < K
                       /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], (<<"Win", 4>>))]
                       /\ pc' = [pc EXCEPT ![2] = "relay_N2"]
                       /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, 
                                       msg_N3, first_N3, msg_N4, first_N4 >>

relay_N2 == /\ pc[2] = "relay_N2"
            /\ \E m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}:
                 /\ Len(q[<<(Pred(2)), 2>>]) > 0
                 /\ Head(q[<<(Pred(2)), 2>>]) = m
                 /\ q' = [q EXCEPT ![<<(Pred(2)), 2>>] = Tail(q[<<(Pred(2)), 2>>])]
                 /\ msg_N2' = m
            /\ pc' = [pc EXCEPT ![2] = "relay_classify_N2"]
            /\ UNCHANGED << msg_N1, first_N1, first_N2, msg_N3, first_N3, 
                            msg_N4, first_N4 >>

relay_classify_N2 == /\ pc[2] = "relay_classify_N2"
                     /\ IF msg_N2[1] = "Win" /\ msg_N2[2] = 2
                           THEN /\ pc' = [pc EXCEPT ![2] = "relay_me_N2"]
                           ELSE /\ pc' = [pc EXCEPT ![2] = "relay_forward_N2"]
                     /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, 
                                     msg_N3, first_N3, msg_N4, first_N4 >>

relay_me_N2 == /\ pc[2] = "relay_me_N2"
               /\ Len(q[<<2, (Succ(2))>>]) < K
               /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], msg_N2)]
               /\ pc' = [pc EXCEPT ![2] = "Done"]
               /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                               first_N3, msg_N4, first_N4 >>

relay_forward_N2 == /\ pc[2] = "relay_forward_N2"
                    /\ Len(q[<<2, (Succ(2))>>]) < K
                    /\ q' = [q EXCEPT ![<<2, (Succ(2))>>] = Append(q[<<2, (Succ(2))>>], msg_N2)]
                    /\ IF msg_N2[1] = "Win"
                          THEN /\ pc' = [pc EXCEPT ![2] = "Done"]
                          ELSE /\ pc' = [pc EXCEPT ![2] = "relay_N2"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

Participant_N2 == initial_send_N2 \/ active_N2 \/ classify_N2
                     \/ active_me_N2 \/ active_other_N2 \/ elected_me_N2
                     \/ forward_first_N2 \/ second_receive_N2 \/ compare_N2
                     \/ new_candidate_N2 \/ await_maximum_N2
                     \/ announce_maximum_N2 \/ relay_N2
                     \/ relay_classify_N2 \/ relay_me_N2
                     \/ relay_forward_N2

initial_send_N3 == /\ pc[3] = "initial_send_N3"
                   /\ Len(q[<<3, (Succ(3))>>]) < K
                   /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], (<<"One", 3>>))]
                   /\ pc' = [pc EXCEPT ![3] = "active_N3"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

active_N3 == /\ pc[3] = "active_N3"
             /\ \E m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}:
                  /\ Len(q[<<(Pred(3)), 3>>]) > 0
                  /\ Head(q[<<(Pred(3)), 3>>]) = m
                  /\ q' = [q EXCEPT ![<<(Pred(3)), 3>>] = Tail(q[<<(Pred(3)), 3>>])]
                  /\ msg_N3' = m
             /\ pc' = [pc EXCEPT ![3] = "classify_N3"]
             /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, first_N3, 
                             msg_N4, first_N4 >>

classify_N3 == /\ pc[3] = "classify_N3"
               /\ IF msg_N3[1] = "Win"
                     THEN /\ IF msg_N3[2] = 3
                                THEN /\ pc' = [pc EXCEPT ![3] = "active_me_N3"]
                                ELSE /\ pc' = [pc EXCEPT ![3] = "active_other_N3"]
                          /\ UNCHANGED first_N3
                     ELSE /\ IF msg_N3[2] = 3
                                THEN /\ pc' = [pc EXCEPT ![3] = "elected_me_N3"]
                                     /\ UNCHANGED first_N3
                                ELSE /\ first_N3' = msg_N3[2]
                                     /\ pc' = [pc EXCEPT ![3] = "forward_first_N3"]
               /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                               msg_N4, first_N4 >>

active_me_N3 == /\ pc[3] = "active_me_N3"
                /\ Len(q[<<3, (Succ(3))>>]) < K
                /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], msg_N3)]
                /\ pc' = [pc EXCEPT ![3] = "relay_N3"]
                /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                first_N3, msg_N4, first_N4 >>

active_other_N3 == /\ pc[3] = "active_other_N3"
                   /\ Len(q[<<3, (Succ(3))>>]) < K
                   /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], msg_N3)]
                   /\ pc' = [pc EXCEPT ![3] = "relay_N3"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

elected_me_N3 == /\ pc[3] = "elected_me_N3"
                 /\ Len(q[<<3, (Succ(3))>>]) < K
                 /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], (<<"Win", 3>>))]
                 /\ pc' = [pc EXCEPT ![3] = "relay_N3"]
                 /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                 first_N3, msg_N4, first_N4 >>

forward_first_N3 == /\ pc[3] = "forward_first_N3"
                    /\ Len(q[<<3, (Succ(3))>>]) < K
                    /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], (<<"Two", first_N3>>))]
                    /\ pc' = [pc EXCEPT ![3] = "second_receive_N3"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

second_receive_N3 == /\ pc[3] = "second_receive_N3"
                     /\ \E n \in Nodes:
                          /\ Len(q[<<(Pred(3)), 3>>]) > 0
                          /\ Head(q[<<(Pred(3)), 3>>]) = (<<"Two", n>>)
                          /\ q' = [q EXCEPT ![<<(Pred(3)), 3>>] = Tail(q[<<(Pred(3)), 3>>])]
                          /\ msg_N3' = <<"Two", n>>
                     /\ pc' = [pc EXCEPT ![3] = "compare_N3"]
                     /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, 
                                     first_N3, msg_N4, first_N4 >>

compare_N3 == /\ pc[3] = "compare_N3"
              /\ IF first_N3 > 3 /\ msg_N3[2] < first_N3
                    THEN /\ pc' = [pc EXCEPT ![3] = "new_candidate_N3"]
                    ELSE /\ pc' = [pc EXCEPT ![3] = "relay_N3"]
              /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                              first_N3, msg_N4, first_N4 >>

new_candidate_N3 == /\ pc[3] = "new_candidate_N3"
                    /\ Len(q[<<3, (Succ(3))>>]) < K
                    /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], (<<"One", first_N3>>))]
                    /\ IF first_N3 = 4
                          THEN /\ pc' = [pc EXCEPT ![3] = "await_maximum_N3"]
                          ELSE /\ pc' = [pc EXCEPT ![3] = "active_N3"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

await_maximum_N3 == /\ pc[3] = "await_maximum_N3"
                    /\ Len(q[<<(Pred(3)), 3>>]) > 0
                    /\ Head(q[<<(Pred(3)), 3>>]) = (<<"One", 4>>)
                    /\ q' = [q EXCEPT ![<<(Pred(3)), 3>>] = Tail(q[<<(Pred(3)), 3>>])]
                    /\ pc' = [pc EXCEPT ![3] = "announce_maximum_N3"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

announce_maximum_N3 == /\ pc[3] = "announce_maximum_N3"
                       /\ Len(q[<<3, (Succ(3))>>]) < K
                       /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], (<<"Win", 4>>))]
                       /\ pc' = [pc EXCEPT ![3] = "relay_N3"]
                       /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, 
                                       msg_N3, first_N3, msg_N4, first_N4 >>

relay_N3 == /\ pc[3] = "relay_N3"
            /\ \E m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}:
                 /\ Len(q[<<(Pred(3)), 3>>]) > 0
                 /\ Head(q[<<(Pred(3)), 3>>]) = m
                 /\ q' = [q EXCEPT ![<<(Pred(3)), 3>>] = Tail(q[<<(Pred(3)), 3>>])]
                 /\ msg_N3' = m
            /\ pc' = [pc EXCEPT ![3] = "relay_classify_N3"]
            /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, first_N3, 
                            msg_N4, first_N4 >>

relay_classify_N3 == /\ pc[3] = "relay_classify_N3"
                     /\ IF msg_N3[1] = "Win" /\ msg_N3[2] = 3
                           THEN /\ pc' = [pc EXCEPT ![3] = "relay_me_N3"]
                           ELSE /\ pc' = [pc EXCEPT ![3] = "relay_forward_N3"]
                     /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, 
                                     msg_N3, first_N3, msg_N4, first_N4 >>

relay_me_N3 == /\ pc[3] = "relay_me_N3"
               /\ Len(q[<<3, (Succ(3))>>]) < K
               /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], msg_N3)]
               /\ pc' = [pc EXCEPT ![3] = "Done"]
               /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                               first_N3, msg_N4, first_N4 >>

relay_forward_N3 == /\ pc[3] = "relay_forward_N3"
                    /\ Len(q[<<3, (Succ(3))>>]) < K
                    /\ q' = [q EXCEPT ![<<3, (Succ(3))>>] = Append(q[<<3, (Succ(3))>>], msg_N3)]
                    /\ IF msg_N3[1] = "Win"
                          THEN /\ pc' = [pc EXCEPT ![3] = "Done"]
                          ELSE /\ pc' = [pc EXCEPT ![3] = "relay_N3"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

Participant_N3 == initial_send_N3 \/ active_N3 \/ classify_N3
                     \/ active_me_N3 \/ active_other_N3 \/ elected_me_N3
                     \/ forward_first_N3 \/ second_receive_N3 \/ compare_N3
                     \/ new_candidate_N3 \/ await_maximum_N3
                     \/ announce_maximum_N3 \/ relay_N3
                     \/ relay_classify_N3 \/ relay_me_N3
                     \/ relay_forward_N3

initial_send_N4 == /\ pc[4] = "initial_send_N4"
                   /\ Len(q[<<4, (Succ(4))>>]) < K
                   /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], (<<"One", 4>>))]
                   /\ pc' = [pc EXCEPT ![4] = "active_N4"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

active_N4 == /\ pc[4] = "active_N4"
             /\ \E m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}:
                  /\ Len(q[<<(Pred(4)), 4>>]) > 0
                  /\ Head(q[<<(Pred(4)), 4>>]) = m
                  /\ q' = [q EXCEPT ![<<(Pred(4)), 4>>] = Tail(q[<<(Pred(4)), 4>>])]
                  /\ msg_N4' = m
             /\ pc' = [pc EXCEPT ![4] = "classify_N4"]
             /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                             first_N3, first_N4 >>

classify_N4 == /\ pc[4] = "classify_N4"
               /\ IF msg_N4[1] = "Win"
                     THEN /\ IF msg_N4[2] = 4
                                THEN /\ pc' = [pc EXCEPT ![4] = "active_me_N4"]
                                ELSE /\ pc' = [pc EXCEPT ![4] = "active_other_N4"]
                          /\ UNCHANGED first_N4
                     ELSE /\ IF msg_N4[2] = 4
                                THEN /\ pc' = [pc EXCEPT ![4] = "elected_me_N4"]
                                     /\ UNCHANGED first_N4
                                ELSE /\ first_N4' = msg_N4[2]
                                     /\ pc' = [pc EXCEPT ![4] = "forward_first_N4"]
               /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                               first_N3, msg_N4 >>

active_me_N4 == /\ pc[4] = "active_me_N4"
                /\ Len(q[<<4, (Succ(4))>>]) < K
                /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], msg_N4)]
                /\ pc' = [pc EXCEPT ![4] = "relay_N4"]
                /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                first_N3, msg_N4, first_N4 >>

active_other_N4 == /\ pc[4] = "active_other_N4"
                   /\ Len(q[<<4, (Succ(4))>>]) < K
                   /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], msg_N4)]
                   /\ pc' = [pc EXCEPT ![4] = "relay_N4"]
                   /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                   first_N3, msg_N4, first_N4 >>

elected_me_N4 == /\ pc[4] = "elected_me_N4"
                 /\ Len(q[<<4, (Succ(4))>>]) < K
                 /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], (<<"Win", 4>>))]
                 /\ pc' = [pc EXCEPT ![4] = "relay_N4"]
                 /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                 first_N3, msg_N4, first_N4 >>

forward_first_N4 == /\ pc[4] = "forward_first_N4"
                    /\ Len(q[<<4, (Succ(4))>>]) < K
                    /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], (<<"Two", first_N4>>))]
                    /\ pc' = [pc EXCEPT ![4] = "second_receive_N4"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

second_receive_N4 == /\ pc[4] = "second_receive_N4"
                     /\ \E n \in Nodes:
                          /\ Len(q[<<(Pred(4)), 4>>]) > 0
                          /\ Head(q[<<(Pred(4)), 4>>]) = (<<"Two", n>>)
                          /\ q' = [q EXCEPT ![<<(Pred(4)), 4>>] = Tail(q[<<(Pred(4)), 4>>])]
                          /\ msg_N4' = <<"Two", n>>
                     /\ pc' = [pc EXCEPT ![4] = "compare_N4"]
                     /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, 
                                     msg_N3, first_N3, first_N4 >>

compare_N4 == /\ pc[4] = "compare_N4"
              /\ IF first_N4 > 4 /\ msg_N4[2] < first_N4
                    THEN /\ pc' = [pc EXCEPT ![4] = "new_candidate_N4"]
                    ELSE /\ pc' = [pc EXCEPT ![4] = "relay_N4"]
              /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                              first_N3, msg_N4, first_N4 >>

new_candidate_N4 == /\ pc[4] = "new_candidate_N4"
                    /\ Len(q[<<4, (Succ(4))>>]) < K
                    /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], (<<"One", first_N4>>))]
                    /\ IF first_N4 = 4
                          THEN /\ pc' = [pc EXCEPT ![4] = "await_maximum_N4"]
                          ELSE /\ pc' = [pc EXCEPT ![4] = "active_N4"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

await_maximum_N4 == /\ pc[4] = "await_maximum_N4"
                    /\ Len(q[<<(Pred(4)), 4>>]) > 0
                    /\ Head(q[<<(Pred(4)), 4>>]) = (<<"One", 4>>)
                    /\ q' = [q EXCEPT ![<<(Pred(4)), 4>>] = Tail(q[<<(Pred(4)), 4>>])]
                    /\ pc' = [pc EXCEPT ![4] = "announce_maximum_N4"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

announce_maximum_N4 == /\ pc[4] = "announce_maximum_N4"
                       /\ Len(q[<<4, (Succ(4))>>]) < K
                       /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], (<<"Win", 4>>))]
                       /\ pc' = [pc EXCEPT ![4] = "relay_N4"]
                       /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, 
                                       msg_N3, first_N3, msg_N4, first_N4 >>

relay_N4 == /\ pc[4] = "relay_N4"
            /\ \E m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}:
                 /\ Len(q[<<(Pred(4)), 4>>]) > 0
                 /\ Head(q[<<(Pred(4)), 4>>]) = m
                 /\ q' = [q EXCEPT ![<<(Pred(4)), 4>>] = Tail(q[<<(Pred(4)), 4>>])]
                 /\ msg_N4' = m
            /\ pc' = [pc EXCEPT ![4] = "relay_classify_N4"]
            /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                            first_N3, first_N4 >>

relay_classify_N4 == /\ pc[4] = "relay_classify_N4"
                     /\ IF msg_N4[1] = "Win" /\ msg_N4[2] = 4
                           THEN /\ pc' = [pc EXCEPT ![4] = "relay_me_N4"]
                           ELSE /\ pc' = [pc EXCEPT ![4] = "relay_forward_N4"]
                     /\ UNCHANGED << q, msg_N1, first_N1, msg_N2, first_N2, 
                                     msg_N3, first_N3, msg_N4, first_N4 >>

relay_me_N4 == /\ pc[4] = "relay_me_N4"
               /\ Len(q[<<4, (Succ(4))>>]) < K
               /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], msg_N4)]
               /\ pc' = [pc EXCEPT ![4] = "Done"]
               /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                               first_N3, msg_N4, first_N4 >>

relay_forward_N4 == /\ pc[4] = "relay_forward_N4"
                    /\ Len(q[<<4, (Succ(4))>>]) < K
                    /\ q' = [q EXCEPT ![<<4, (Succ(4))>>] = Append(q[<<4, (Succ(4))>>], msg_N4)]
                    /\ IF msg_N4[1] = "Win"
                          THEN /\ pc' = [pc EXCEPT ![4] = "Done"]
                          ELSE /\ pc' = [pc EXCEPT ![4] = "relay_N4"]
                    /\ UNCHANGED << msg_N1, first_N1, msg_N2, first_N2, msg_N3, 
                                    first_N3, msg_N4, first_N4 >>

Participant_N4 == initial_send_N4 \/ active_N4 \/ classify_N4
                     \/ active_me_N4 \/ active_other_N4 \/ elected_me_N4
                     \/ forward_first_N4 \/ second_receive_N4 \/ compare_N4
                     \/ new_candidate_N4 \/ await_maximum_N4
                     \/ announce_maximum_N4 \/ relay_N4
                     \/ relay_classify_N4 \/ relay_me_N4
                     \/ relay_forward_N4

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Participant_N1 \/ Participant_N2 \/ Participant_N3
           \/ Participant_N4
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ WF_vars(Participant_N1)
        /\ WF_vars(Participant_N2)
        /\ WF_vars(Participant_N3)
        /\ WF_vars(Participant_N4)

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

SingleLeader == [](~((pc[1] = "relay_me_N1") /\ (pc[2] = "relay_me_N2")) /\ ~((pc[1] = "relay_me_N1") /\ (pc[3] = "relay_me_N3")) /\ ~((pc[1] = "relay_me_N1") /\ (pc[4] = "relay_me_N4")) /\ ~((pc[2] = "relay_me_N2") /\ (pc[3] = "relay_me_N3")) /\ ~((pc[2] = "relay_me_N2") /\ (pc[4] = "relay_me_N4")) /\ ~((pc[3] = "relay_me_N3") /\ (pc[4] = "relay_me_N4")))

LeaderElected == <>((pc[1] = "relay_me_N1") \/ (pc[2] = "relay_me_N2") \/ (pc[3] = "relay_me_N3") \/ (pc[4] = "relay_me_N4"))

MaxIdIsLeader == <>(pc[4] = "relay_me_N4")

ProtocolFinishes == <>(\A n \in Nodes: pc[n] = "Done")
=============================================================================
