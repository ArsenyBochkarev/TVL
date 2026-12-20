---------------- MODULE RingDKR_nonparam_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..12
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 12 THEN 1 ELSE n + 1
Pred(n) == IF n = 1 THEN 12 ELSE n - 1

(* --algorithm RingDKR_nonparam_x3 {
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
            if (first_N1 = 12) {
            await_maximum_N1:
              Receive(1, Pred(1), <<"One", 12>>);
            announce_maximum_N1:
              Send(1, Succ(1), <<"Win", 12>>);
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
            if (first_N2 = 12) {
            await_maximum_N2:
              Receive(2, Pred(2), <<"One", 12>>);
            announce_maximum_N2:
              Send(2, Succ(2), <<"Win", 12>>);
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
            if (first_N3 = 12) {
            await_maximum_N3:
              Receive(3, Pred(3), <<"One", 12>>);
            announce_maximum_N3:
              Send(3, Succ(3), <<"Win", 12>>);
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
            if (first_N4 = 12) {
            await_maximum_N4:
              Receive(4, Pred(4), <<"One", 12>>);
            announce_maximum_N4:
              Send(4, Succ(4), <<"Win", 12>>);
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

  fair process (Participant_N5 = 5)
  variables msg_N5 = <<"", 0>>, first_N5 = 0;
  {
  initial_send_N5:
    Send(5, Succ(5), <<"One", 5>>);
  active_N5:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(5, Pred(5), m);
        msg_N5 := m;
      };
    classify_N5:
      if (msg_N5[1] = "Win") {
        if (msg_N5[2] = 5) {
        active_me_N5:
          Send(5, Succ(5), msg_N5);
          goto relay_N5;
        } else {
        active_other_N5:
          Send(5, Succ(5), msg_N5);
          goto relay_N5;
        };
      } else {
        if (msg_N5[2] = 5) {
        elected_me_N5:
          Send(5, Succ(5), <<"Win", 5>>);
          goto relay_N5;
        } else {
          first_N5 := msg_N5[2];
        forward_first_N5:
          Send(5, Succ(5), <<"Two", first_N5>>);
        second_receive_N5:
          with (n \in Nodes) {
            Receive(5, Pred(5), <<"Two", n>>);
            msg_N5 := <<"Two", n>>;
          };
        compare_N5:
          if (first_N5 > 5 /\ msg_N5[2] < first_N5) {
          new_candidate_N5:
            Send(5, Succ(5), <<"One", first_N5>>);
            if (first_N5 = 12) {
            await_maximum_N5:
              Receive(5, Pred(5), <<"One", 12>>);
            announce_maximum_N5:
              Send(5, Succ(5), <<"Win", 12>>);
              goto relay_N5;
            };
          } else {
            goto relay_N5;
          };
        };
      };
    };
  relay_N5:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(5, Pred(5), m);
        msg_N5 := m;
      };
    relay_classify_N5:
      if (msg_N5[1] = "Win" /\ msg_N5[2] = 5) {
      relay_me_N5:
        Send(5, Succ(5), msg_N5);
        goto Done;
      } else {
      relay_forward_N5:
        Send(5, Succ(5), msg_N5);
        if (msg_N5[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N6 = 6)
  variables msg_N6 = <<"", 0>>, first_N6 = 0;
  {
  initial_send_N6:
    Send(6, Succ(6), <<"One", 6>>);
  active_N6:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(6, Pred(6), m);
        msg_N6 := m;
      };
    classify_N6:
      if (msg_N6[1] = "Win") {
        if (msg_N6[2] = 6) {
        active_me_N6:
          Send(6, Succ(6), msg_N6);
          goto relay_N6;
        } else {
        active_other_N6:
          Send(6, Succ(6), msg_N6);
          goto relay_N6;
        };
      } else {
        if (msg_N6[2] = 6) {
        elected_me_N6:
          Send(6, Succ(6), <<"Win", 6>>);
          goto relay_N6;
        } else {
          first_N6 := msg_N6[2];
        forward_first_N6:
          Send(6, Succ(6), <<"Two", first_N6>>);
        second_receive_N6:
          with (n \in Nodes) {
            Receive(6, Pred(6), <<"Two", n>>);
            msg_N6 := <<"Two", n>>;
          };
        compare_N6:
          if (first_N6 > 6 /\ msg_N6[2] < first_N6) {
          new_candidate_N6:
            Send(6, Succ(6), <<"One", first_N6>>);
            if (first_N6 = 12) {
            await_maximum_N6:
              Receive(6, Pred(6), <<"One", 12>>);
            announce_maximum_N6:
              Send(6, Succ(6), <<"Win", 12>>);
              goto relay_N6;
            };
          } else {
            goto relay_N6;
          };
        };
      };
    };
  relay_N6:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(6, Pred(6), m);
        msg_N6 := m;
      };
    relay_classify_N6:
      if (msg_N6[1] = "Win" /\ msg_N6[2] = 6) {
      relay_me_N6:
        Send(6, Succ(6), msg_N6);
        goto Done;
      } else {
      relay_forward_N6:
        Send(6, Succ(6), msg_N6);
        if (msg_N6[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N7 = 7)
  variables msg_N7 = <<"", 0>>, first_N7 = 0;
  {
  initial_send_N7:
    Send(7, Succ(7), <<"One", 7>>);
  active_N7:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(7, Pred(7), m);
        msg_N7 := m;
      };
    classify_N7:
      if (msg_N7[1] = "Win") {
        if (msg_N7[2] = 7) {
        active_me_N7:
          Send(7, Succ(7), msg_N7);
          goto relay_N7;
        } else {
        active_other_N7:
          Send(7, Succ(7), msg_N7);
          goto relay_N7;
        };
      } else {
        if (msg_N7[2] = 7) {
        elected_me_N7:
          Send(7, Succ(7), <<"Win", 7>>);
          goto relay_N7;
        } else {
          first_N7 := msg_N7[2];
        forward_first_N7:
          Send(7, Succ(7), <<"Two", first_N7>>);
        second_receive_N7:
          with (n \in Nodes) {
            Receive(7, Pred(7), <<"Two", n>>);
            msg_N7 := <<"Two", n>>;
          };
        compare_N7:
          if (first_N7 > 7 /\ msg_N7[2] < first_N7) {
          new_candidate_N7:
            Send(7, Succ(7), <<"One", first_N7>>);
            if (first_N7 = 12) {
            await_maximum_N7:
              Receive(7, Pred(7), <<"One", 12>>);
            announce_maximum_N7:
              Send(7, Succ(7), <<"Win", 12>>);
              goto relay_N7;
            };
          } else {
            goto relay_N7;
          };
        };
      };
    };
  relay_N7:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(7, Pred(7), m);
        msg_N7 := m;
      };
    relay_classify_N7:
      if (msg_N7[1] = "Win" /\ msg_N7[2] = 7) {
      relay_me_N7:
        Send(7, Succ(7), msg_N7);
        goto Done;
      } else {
      relay_forward_N7:
        Send(7, Succ(7), msg_N7);
        if (msg_N7[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N8 = 8)
  variables msg_N8 = <<"", 0>>, first_N8 = 0;
  {
  initial_send_N8:
    Send(8, Succ(8), <<"One", 8>>);
  active_N8:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(8, Pred(8), m);
        msg_N8 := m;
      };
    classify_N8:
      if (msg_N8[1] = "Win") {
        if (msg_N8[2] = 8) {
        active_me_N8:
          Send(8, Succ(8), msg_N8);
          goto relay_N8;
        } else {
        active_other_N8:
          Send(8, Succ(8), msg_N8);
          goto relay_N8;
        };
      } else {
        if (msg_N8[2] = 8) {
        elected_me_N8:
          Send(8, Succ(8), <<"Win", 8>>);
          goto relay_N8;
        } else {
          first_N8 := msg_N8[2];
        forward_first_N8:
          Send(8, Succ(8), <<"Two", first_N8>>);
        second_receive_N8:
          with (n \in Nodes) {
            Receive(8, Pred(8), <<"Two", n>>);
            msg_N8 := <<"Two", n>>;
          };
        compare_N8:
          if (first_N8 > 8 /\ msg_N8[2] < first_N8) {
          new_candidate_N8:
            Send(8, Succ(8), <<"One", first_N8>>);
            if (first_N8 = 12) {
            await_maximum_N8:
              Receive(8, Pred(8), <<"One", 12>>);
            announce_maximum_N8:
              Send(8, Succ(8), <<"Win", 12>>);
              goto relay_N8;
            };
          } else {
            goto relay_N8;
          };
        };
      };
    };
  relay_N8:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(8, Pred(8), m);
        msg_N8 := m;
      };
    relay_classify_N8:
      if (msg_N8[1] = "Win" /\ msg_N8[2] = 8) {
      relay_me_N8:
        Send(8, Succ(8), msg_N8);
        goto Done;
      } else {
      relay_forward_N8:
        Send(8, Succ(8), msg_N8);
        if (msg_N8[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N9 = 9)
  variables msg_N9 = <<"", 0>>, first_N9 = 0;
  {
  initial_send_N9:
    Send(9, Succ(9), <<"One", 9>>);
  active_N9:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(9, Pred(9), m);
        msg_N9 := m;
      };
    classify_N9:
      if (msg_N9[1] = "Win") {
        if (msg_N9[2] = 9) {
        active_me_N9:
          Send(9, Succ(9), msg_N9);
          goto relay_N9;
        } else {
        active_other_N9:
          Send(9, Succ(9), msg_N9);
          goto relay_N9;
        };
      } else {
        if (msg_N9[2] = 9) {
        elected_me_N9:
          Send(9, Succ(9), <<"Win", 9>>);
          goto relay_N9;
        } else {
          first_N9 := msg_N9[2];
        forward_first_N9:
          Send(9, Succ(9), <<"Two", first_N9>>);
        second_receive_N9:
          with (n \in Nodes) {
            Receive(9, Pred(9), <<"Two", n>>);
            msg_N9 := <<"Two", n>>;
          };
        compare_N9:
          if (first_N9 > 9 /\ msg_N9[2] < first_N9) {
          new_candidate_N9:
            Send(9, Succ(9), <<"One", first_N9>>);
            if (first_N9 = 12) {
            await_maximum_N9:
              Receive(9, Pred(9), <<"One", 12>>);
            announce_maximum_N9:
              Send(9, Succ(9), <<"Win", 12>>);
              goto relay_N9;
            };
          } else {
            goto relay_N9;
          };
        };
      };
    };
  relay_N9:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(9, Pred(9), m);
        msg_N9 := m;
      };
    relay_classify_N9:
      if (msg_N9[1] = "Win" /\ msg_N9[2] = 9) {
      relay_me_N9:
        Send(9, Succ(9), msg_N9);
        goto Done;
      } else {
      relay_forward_N9:
        Send(9, Succ(9), msg_N9);
        if (msg_N9[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N10 = 10)
  variables msg_N10 = <<"", 0>>, first_N10 = 0;
  {
  initial_send_N10:
    Send(10, Succ(10), <<"One", 10>>);
  active_N10:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(10, Pred(10), m);
        msg_N10 := m;
      };
    classify_N10:
      if (msg_N10[1] = "Win") {
        if (msg_N10[2] = 10) {
        active_me_N10:
          Send(10, Succ(10), msg_N10);
          goto relay_N10;
        } else {
        active_other_N10:
          Send(10, Succ(10), msg_N10);
          goto relay_N10;
        };
      } else {
        if (msg_N10[2] = 10) {
        elected_me_N10:
          Send(10, Succ(10), <<"Win", 10>>);
          goto relay_N10;
        } else {
          first_N10 := msg_N10[2];
        forward_first_N10:
          Send(10, Succ(10), <<"Two", first_N10>>);
        second_receive_N10:
          with (n \in Nodes) {
            Receive(10, Pred(10), <<"Two", n>>);
            msg_N10 := <<"Two", n>>;
          };
        compare_N10:
          if (first_N10 > 10 /\ msg_N10[2] < first_N10) {
          new_candidate_N10:
            Send(10, Succ(10), <<"One", first_N10>>);
            if (first_N10 = 12) {
            await_maximum_N10:
              Receive(10, Pred(10), <<"One", 12>>);
            announce_maximum_N10:
              Send(10, Succ(10), <<"Win", 12>>);
              goto relay_N10;
            };
          } else {
            goto relay_N10;
          };
        };
      };
    };
  relay_N10:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(10, Pred(10), m);
        msg_N10 := m;
      };
    relay_classify_N10:
      if (msg_N10[1] = "Win" /\ msg_N10[2] = 10) {
      relay_me_N10:
        Send(10, Succ(10), msg_N10);
        goto Done;
      } else {
      relay_forward_N10:
        Send(10, Succ(10), msg_N10);
        if (msg_N10[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N11 = 11)
  variables msg_N11 = <<"", 0>>, first_N11 = 0;
  {
  initial_send_N11:
    Send(11, Succ(11), <<"One", 11>>);
  active_N11:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(11, Pred(11), m);
        msg_N11 := m;
      };
    classify_N11:
      if (msg_N11[1] = "Win") {
        if (msg_N11[2] = 11) {
        active_me_N11:
          Send(11, Succ(11), msg_N11);
          goto relay_N11;
        } else {
        active_other_N11:
          Send(11, Succ(11), msg_N11);
          goto relay_N11;
        };
      } else {
        if (msg_N11[2] = 11) {
        elected_me_N11:
          Send(11, Succ(11), <<"Win", 11>>);
          goto relay_N11;
        } else {
          first_N11 := msg_N11[2];
        forward_first_N11:
          Send(11, Succ(11), <<"Two", first_N11>>);
        second_receive_N11:
          with (n \in Nodes) {
            Receive(11, Pred(11), <<"Two", n>>);
            msg_N11 := <<"Two", n>>;
          };
        compare_N11:
          if (first_N11 > 11 /\ msg_N11[2] < first_N11) {
          new_candidate_N11:
            Send(11, Succ(11), <<"One", first_N11>>);
            if (first_N11 = 12) {
            await_maximum_N11:
              Receive(11, Pred(11), <<"One", 12>>);
            announce_maximum_N11:
              Send(11, Succ(11), <<"Win", 12>>);
              goto relay_N11;
            };
          } else {
            goto relay_N11;
          };
        };
      };
    };
  relay_N11:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(11, Pred(11), m);
        msg_N11 := m;
      };
    relay_classify_N11:
      if (msg_N11[1] = "Win" /\ msg_N11[2] = 11) {
      relay_me_N11:
        Send(11, Succ(11), msg_N11);
        goto Done;
      } else {
      relay_forward_N11:
        Send(11, Succ(11), msg_N11);
        if (msg_N11[1] = "Win") { goto Done; };
      };
    };
  }

  fair process (Participant_N12 = 12)
  variables msg_N12 = <<"", 0>>, first_N12 = 0;
  {
  initial_send_N12:
    Send(12, Succ(12), <<"One", 12>>);
  active_N12:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(12, Pred(12), m);
        msg_N12 := m;
      };
    classify_N12:
      if (msg_N12[1] = "Win") {
        if (msg_N12[2] = 12) {
        active_me_N12:
          Send(12, Succ(12), msg_N12);
          goto relay_N12;
        } else {
        active_other_N12:
          Send(12, Succ(12), msg_N12);
          goto relay_N12;
        };
      } else {
        if (msg_N12[2] = 12) {
        elected_me_N12:
          Send(12, Succ(12), <<"Win", 12>>);
          goto relay_N12;
        } else {
          first_N12 := msg_N12[2];
        forward_first_N12:
          Send(12, Succ(12), <<"Two", first_N12>>);
        second_receive_N12:
          with (n \in Nodes) {
            Receive(12, Pred(12), <<"Two", n>>);
            msg_N12 := <<"Two", n>>;
          };
        compare_N12:
          if (first_N12 > 12 /\ msg_N12[2] < first_N12) {
          new_candidate_N12:
            Send(12, Succ(12), <<"One", first_N12>>);
            if (first_N12 = 12) {
            await_maximum_N12:
              Receive(12, Pred(12), <<"One", 12>>);
            announce_maximum_N12:
              Send(12, Succ(12), <<"Win", 12>>);
              goto relay_N12;
            };
          } else {
            goto relay_N12;
          };
        };
      };
    };
  relay_N12:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(12, Pred(12), m);
        msg_N12 := m;
      };
    relay_classify_N12:
      if (msg_N12[1] = "Win" /\ msg_N12[2] = 12) {
      relay_me_N12:
        Send(12, Succ(12), msg_N12);
        goto Done;
      } else {
      relay_forward_N12:
        Send(12, Succ(12), msg_N12);
        if (msg_N12[1] = "Win") { goto Done; };
      };
    };
  }
} *)

\* BEGIN TRANSLATION
\* END TRANSLATION

ME(n) == CASE n = 1 -> pc[n] = "relay_me_N1" [] n = 2 -> pc[n] = "relay_me_N2" [] n = 3 -> pc[n] = "relay_me_N3" [] n = 4 -> pc[n] = "relay_me_N4" [] n = 5 -> pc[n] = "relay_me_N5" [] n = 6 -> pc[n] = "relay_me_N6" [] n = 7 -> pc[n] = "relay_me_N7" [] n = 8 -> pc[n] = "relay_me_N8" [] n = 9 -> pc[n] = "relay_me_N9" [] n = 10 -> pc[n] = "relay_me_N10" [] n = 11 -> pc[n] = "relay_me_N11" [] n = 12 -> pc[n] = "relay_me_N12"

SingleLeader == [](Cardinality({n \in Nodes: ME(n)}) <= 1)
LeaderElected == <>(\E n \in Nodes: ME(n))
MaxIdIsLeader == <>ME(12)
ProtocolFinishes == <>(\A n \in Nodes: pc[n] = "Done")

=============================================================================
