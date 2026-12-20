---------------- MODULE RingLCR_nonparam_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..12
Peers(n) == SelectSeq(<<1,2,3,4,5,6,7,8,9,10,11,12>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 12 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 12 ELSE n-1

\* LCR with a FIFO per link, transient send labels and all active/passive choices.
(* --algorithm RingLCR_nonparam_x3 {
  variables q = [edge \in Links |-> <<>>];

  macro Send(dst, value) {
    await Len(q[<<self,dst>>]) < K;
    q[<<self,dst>>] := Append(q[<<self,dst>>],value);
  }
  macro Receive(src, value) {
    await q[<<src,self>>] # <<>>;
    await Head(q[<<src,self>>]) = value;
    q[<<src,self>>] := Tail(q[<<src,self>>]);
  }

  fair process (Participant_1 \in {1})
  variables msg = 0, active = FALSE;
  {
  start_1:
    either { active := TRUE; goto snt_1; } or { goto listen_1; };
  snt_1:
    Send(Succ(self), self);
  listen_1:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_1; }
    else if (FALSE) { goto listen_1; }
    else if (msg = self) {
      if (active) { goto me_1; } else { goto passive_stop_1; };
    } else if (active /\ msg < self) { goto listen_1; }
    else { goto forward_1; };
  forward_1:
    Send(Succ(self),msg); goto listen_1;
  me_1:
    Send(Succ(self),0); goto wait_stop_1;
  passive_stop_1:
    Send(Succ(self),0);
  wait_stop_1:
    Receive(Pred(self),0); goto Done;
  stop_1:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_2 \in {2})
  variables msg = 0, active = FALSE;
  {
  start_2:
    either { active := TRUE; goto snt_2; } or { goto listen_2; };
  snt_2:
    Send(Succ(self), self);
  listen_2:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_2; }
    else if (FALSE) { goto listen_2; }
    else if (msg = self) {
      if (active) { goto me_2; } else { goto passive_stop_2; };
    } else if (active /\ msg < self) { goto listen_2; }
    else { goto forward_2; };
  forward_2:
    Send(Succ(self),msg); goto listen_2;
  me_2:
    Send(Succ(self),0); goto wait_stop_2;
  passive_stop_2:
    Send(Succ(self),0);
  wait_stop_2:
    Receive(Pred(self),0); goto Done;
  stop_2:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_3 \in {3})
  variables msg = 0, active = FALSE;
  {
  start_3:
    either { active := TRUE; goto snt_3; } or { goto listen_3; };
  snt_3:
    Send(Succ(self), self);
  listen_3:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_3; }
    else if (FALSE) { goto listen_3; }
    else if (msg = self) {
      if (active) { goto me_3; } else { goto passive_stop_3; };
    } else if (active /\ msg < self) { goto listen_3; }
    else { goto forward_3; };
  forward_3:
    Send(Succ(self),msg); goto listen_3;
  me_3:
    Send(Succ(self),0); goto wait_stop_3;
  passive_stop_3:
    Send(Succ(self),0);
  wait_stop_3:
    Receive(Pred(self),0); goto Done;
  stop_3:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_4 \in {4})
  variables msg = 0, active = FALSE;
  {
  start_4:
    either { active := TRUE; goto snt_4; } or { goto listen_4; };
  snt_4:
    Send(Succ(self), self);
  listen_4:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_4; }
    else if (FALSE) { goto listen_4; }
    else if (msg = self) {
      if (active) { goto me_4; } else { goto passive_stop_4; };
    } else if (active /\ msg < self) { goto listen_4; }
    else { goto forward_4; };
  forward_4:
    Send(Succ(self),msg); goto listen_4;
  me_4:
    Send(Succ(self),0); goto wait_stop_4;
  passive_stop_4:
    Send(Succ(self),0);
  wait_stop_4:
    Receive(Pred(self),0); goto Done;
  stop_4:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_5 \in {5})
  variables msg = 0, active = FALSE;
  {
  start_5:
    either { active := TRUE; goto snt_5; } or { goto listen_5; };
  snt_5:
    Send(Succ(self), self);
  listen_5:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_5; }
    else if (FALSE) { goto listen_5; }
    else if (msg = self) {
      if (active) { goto me_5; } else { goto passive_stop_5; };
    } else if (active /\ msg < self) { goto listen_5; }
    else { goto forward_5; };
  forward_5:
    Send(Succ(self),msg); goto listen_5;
  me_5:
    Send(Succ(self),0); goto wait_stop_5;
  passive_stop_5:
    Send(Succ(self),0);
  wait_stop_5:
    Receive(Pred(self),0); goto Done;
  stop_5:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_6 \in {6})
  variables msg = 0, active = FALSE;
  {
  start_6:
    either { active := TRUE; goto snt_6; } or { goto listen_6; };
  snt_6:
    Send(Succ(self), self);
  listen_6:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_6; }
    else if (FALSE) { goto listen_6; }
    else if (msg = self) {
      if (active) { goto me_6; } else { goto passive_stop_6; };
    } else if (active /\ msg < self) { goto listen_6; }
    else { goto forward_6; };
  forward_6:
    Send(Succ(self),msg); goto listen_6;
  me_6:
    Send(Succ(self),0); goto wait_stop_6;
  passive_stop_6:
    Send(Succ(self),0);
  wait_stop_6:
    Receive(Pred(self),0); goto Done;
  stop_6:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_7 \in {7})
  variables msg = 0, active = FALSE;
  {
  start_7:
    either { active := TRUE; goto snt_7; } or { goto listen_7; };
  snt_7:
    Send(Succ(self), self);
  listen_7:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_7; }
    else if (FALSE) { goto listen_7; }
    else if (msg = self) {
      if (active) { goto me_7; } else { goto passive_stop_7; };
    } else if (active /\ msg < self) { goto listen_7; }
    else { goto forward_7; };
  forward_7:
    Send(Succ(self),msg); goto listen_7;
  me_7:
    Send(Succ(self),0); goto wait_stop_7;
  passive_stop_7:
    Send(Succ(self),0);
  wait_stop_7:
    Receive(Pred(self),0); goto Done;
  stop_7:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_8 \in {8})
  variables msg = 0, active = FALSE;
  {
  start_8:
    either { active := TRUE; goto snt_8; } or { goto listen_8; };
  snt_8:
    Send(Succ(self), self);
  listen_8:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_8; }
    else if (FALSE) { goto listen_8; }
    else if (msg = self) {
      if (active) { goto me_8; } else { goto passive_stop_8; };
    } else if (active /\ msg < self) { goto listen_8; }
    else { goto forward_8; };
  forward_8:
    Send(Succ(self),msg); goto listen_8;
  me_8:
    Send(Succ(self),0); goto wait_stop_8;
  passive_stop_8:
    Send(Succ(self),0);
  wait_stop_8:
    Receive(Pred(self),0); goto Done;
  stop_8:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_9 \in {9})
  variables msg = 0, active = FALSE;
  {
  start_9:
    either { active := TRUE; goto snt_9; } or { goto listen_9; };
  snt_9:
    Send(Succ(self), self);
  listen_9:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_9; }
    else if (FALSE) { goto listen_9; }
    else if (msg = self) {
      if (active) { goto me_9; } else { goto passive_stop_9; };
    } else if (active /\ msg < self) { goto listen_9; }
    else { goto forward_9; };
  forward_9:
    Send(Succ(self),msg); goto listen_9;
  me_9:
    Send(Succ(self),0); goto wait_stop_9;
  passive_stop_9:
    Send(Succ(self),0);
  wait_stop_9:
    Receive(Pred(self),0); goto Done;
  stop_9:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_10 \in {10})
  variables msg = 0, active = FALSE;
  {
  start_10:
    either { active := TRUE; goto snt_10; } or { goto listen_10; };
  snt_10:
    Send(Succ(self), self);
  listen_10:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_10; }
    else if (FALSE) { goto listen_10; }
    else if (msg = self) {
      if (active) { goto me_10; } else { goto passive_stop_10; };
    } else if (active /\ msg < self) { goto listen_10; }
    else { goto forward_10; };
  forward_10:
    Send(Succ(self),msg); goto listen_10;
  me_10:
    Send(Succ(self),0); goto wait_stop_10;
  passive_stop_10:
    Send(Succ(self),0);
  wait_stop_10:
    Receive(Pred(self),0); goto Done;
  stop_10:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_11 \in {11})
  variables msg = 0, active = FALSE;
  {
  start_11:
    either { active := TRUE; goto snt_11; } or { goto listen_11; };
  snt_11:
    Send(Succ(self), self);
  listen_11:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_11; }
    else if (FALSE) { goto listen_11; }
    else if (msg = self) {
      if (active) { goto me_11; } else { goto passive_stop_11; };
    } else if (active /\ msg < self) { goto listen_11; }
    else { goto forward_11; };
  forward_11:
    Send(Succ(self),msg); goto listen_11;
  me_11:
    Send(Succ(self),0); goto wait_stop_11;
  passive_stop_11:
    Send(Succ(self),0);
  wait_stop_11:
    Receive(Pred(self),0); goto Done;
  stop_11:
    Send(Succ(self),0); goto Done;
  }

  fair process (Participant_12 \in {12})
  variables msg = 0, active = FALSE;
  {
  start_12:
    either { active := TRUE; goto snt_12; } or { goto listen_12; };
  snt_12:
    Send(Succ(self), self);
  listen_12:
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_12; }
    else if (FALSE) { goto listen_12; }
    else if (msg = self) {
      if (active) { goto me_12; } else { goto passive_stop_12; };
    } else if (active /\ msg < self) { goto listen_12; }
    else { goto forward_12; };
  forward_12:
    Send(Succ(self),msg); goto listen_12;
  me_12:
    Send(Succ(self),0); goto wait_stop_12;
  passive_stop_12:
    Send(Succ(self),0);
  wait_stop_12:
    Receive(Pred(self),0); goto Done;
  stop_12:
    Send(Succ(self),0); goto Done;
  }
} *)

\* BEGIN TRANSLATION
\* END TRANSLATION

SNT(n) == CASE n = 1 -> pc[n] = "snt_1" [] n = 2 -> pc[n] = "snt_2" [] n = 3 -> pc[n] = "snt_3" [] n = 4 -> pc[n] = "snt_4" [] n = 5 -> pc[n] = "snt_5" [] n = 6 -> pc[n] = "snt_6" [] n = 7 -> pc[n] = "snt_7" [] n = 8 -> pc[n] = "snt_8" [] n = 9 -> pc[n] = "snt_9" [] n = 10 -> pc[n] = "snt_10" [] n = 11 -> pc[n] = "snt_11" [] n = 12 -> pc[n] = "snt_12"
ME(n) == CASE n = 1 -> pc[n] = "me_1" [] n = 2 -> pc[n] = "me_2" [] n = 3 -> pc[n] = "me_3" [] n = 4 -> pc[n] = "me_4" [] n = 5 -> pc[n] = "me_5" [] n = 6 -> pc[n] = "me_6" [] n = 7 -> pc[n] = "me_7" [] n = 8 -> pc[n] = "me_8" [] n = 9 -> pc[n] = "me_9" [] n = 10 -> pc[n] = "me_10" [] n = 11 -> pc[n] = "me_11" [] n = 12 -> pc[n] = "me_12"

SingleLeader == [](Cardinality({n \in Nodes: ME(n)}) <= 1)
LeaderElected == (\E n \in Nodes: SNT(n)) ~> (\E n \in Nodes: ME(n))
MaxIdWins == SNT(12) ~> ME(12)
ProtocolFinishes == (\E n \in Nodes: SNT(n)) ~> (\A n \in Nodes: pc[n] = "Done")

=============
