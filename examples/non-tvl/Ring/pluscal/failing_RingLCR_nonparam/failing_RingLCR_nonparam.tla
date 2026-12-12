---------------- MODULE failing_RingLCR_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..4
Peers(n) == SelectSeq(<<1,2,3,4>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 4 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 4 ELSE n-1

\* LCR with a FIFO per link, transient send labels and all active/passive choices.
(* --algorithm failing_RingLCR_nonparam {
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
    with (m \in 0..4) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_1; }
    else if (self = 2 /\ msg = 4) { goto listen_1; }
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
    with (m \in 0..4) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_2; }
    else if (self = 2 /\ msg = 4) { goto listen_2; }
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
    with (m \in 0..4) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_3; }
    else if (self = 2 /\ msg = 4) { goto listen_3; }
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
    with (m \in 0..4) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop_4; }
    else if (self = 2 /\ msg = 4) { goto listen_4; }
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
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "2531712a" /\ chksum(tla) = "e82965d9")
\* Process variable msg of process Participant_1 at line 25 col 13 changed to msg_
\* Process variable active of process Participant_1 at line 25 col 22 changed to active_
\* Process variable msg of process Participant_2 at line 52 col 13 changed to msg_P
\* Process variable active of process Participant_2 at line 52 col 22 changed to active_P
\* Process variable msg of process Participant_3 at line 79 col 13 changed to msg_Pa
\* Process variable active of process Participant_3 at line 79 col 22 changed to active_Pa
VARIABLES pc, q, msg_, active_, msg_P, active_P, msg_Pa, active_Pa, msg, 
          active

vars == << pc, q, msg_, active_, msg_P, active_P, msg_Pa, active_Pa, msg, 
           active >>

ProcSet == ({1}) \cup ({2}) \cup ({3}) \cup ({4})

Init == (* Global variables *)
        /\ q = [edge \in Links |-> <<>>]
        (* Process Participant_1 *)
        /\ msg_ = [self \in {1} |-> 0]
        /\ active_ = [self \in {1} |-> FALSE]
        (* Process Participant_2 *)
        /\ msg_P = [self \in {2} |-> 0]
        /\ active_P = [self \in {2} |-> FALSE]
        (* Process Participant_3 *)
        /\ msg_Pa = [self \in {3} |-> 0]
        /\ active_Pa = [self \in {3} |-> FALSE]
        (* Process Participant_4 *)
        /\ msg = [self \in {4} |-> 0]
        /\ active = [self \in {4} |-> FALSE]
        /\ pc = [self \in ProcSet |-> CASE self \in {1} -> "start_1"
                                        [] self \in {2} -> "start_2"
                                        [] self \in {3} -> "start_3"
                                        [] self \in {4} -> "start_4"]

start_1(self) == /\ pc[self] = "start_1"
                 /\ \/ /\ active_' = [active_ EXCEPT ![self] = TRUE]
                       /\ pc' = [pc EXCEPT ![self] = "snt_1"]
                    \/ /\ pc' = [pc EXCEPT ![self] = "listen_1"]
                       /\ UNCHANGED active_
                 /\ UNCHANGED << q, msg_, msg_P, active_P, msg_Pa, active_Pa, 
                                 msg, active >>

snt_1(self) == /\ pc[self] = "snt_1"
               /\ Len(q[<<self,(Succ(self))>>]) < K
               /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],self)]
               /\ pc' = [pc EXCEPT ![self] = "listen_1"]
               /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                               active_Pa, msg, active >>

listen_1(self) == /\ pc[self] = "listen_1"
                  /\ \E m \in 0..4:
                       /\ q[<<(Pred(self)),self>>] # <<>>
                       /\ Head(q[<<(Pred(self)),self>>]) = m
                       /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                       /\ msg_' = [msg_ EXCEPT ![self] = m]
                  /\ IF msg_'[self] = 0
                        THEN /\ pc' = [pc EXCEPT ![self] = "stop_1"]
                        ELSE /\ IF self = 2 /\ msg_'[self] = 4
                                   THEN /\ pc' = [pc EXCEPT ![self] = "listen_1"]
                                   ELSE /\ IF msg_'[self] = self
                                              THEN /\ IF active_[self]
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "me_1"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "passive_stop_1"]
                                              ELSE /\ IF active_[self] /\ msg_'[self] < self
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "listen_1"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "forward_1"]
                  /\ UNCHANGED << active_, msg_P, active_P, msg_Pa, active_Pa, 
                                  msg, active >>

forward_1(self) == /\ pc[self] = "forward_1"
                   /\ Len(q[<<self,(Succ(self))>>]) < K
                   /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],msg_[self])]
                   /\ pc' = [pc EXCEPT ![self] = "listen_1"]
                   /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                   active_Pa, msg, active >>

me_1(self) == /\ pc[self] = "me_1"
              /\ Len(q[<<self,(Succ(self))>>]) < K
              /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
              /\ pc' = [pc EXCEPT ![self] = "wait_stop_1"]
              /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                              active_Pa, msg, active >>

passive_stop_1(self) == /\ pc[self] = "passive_stop_1"
                        /\ Len(q[<<self,(Succ(self))>>]) < K
                        /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                        /\ pc' = [pc EXCEPT ![self] = "wait_stop_1"]
                        /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                        active_Pa, msg, active >>

wait_stop_1(self) == /\ pc[self] = "wait_stop_1"
                     /\ q[<<(Pred(self)),self>>] # <<>>
                     /\ Head(q[<<(Pred(self)),self>>]) = 0
                     /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                     /\ pc' = [pc EXCEPT ![self] = "Done"]
                     /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                     active_Pa, msg, active >>

stop_1(self) == /\ pc[self] = "stop_1"
                /\ Len(q[<<self,(Succ(self))>>]) < K
                /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                active_Pa, msg, active >>

Participant_1(self) == start_1(self) \/ snt_1(self) \/ listen_1(self)
                          \/ forward_1(self) \/ me_1(self)
                          \/ passive_stop_1(self) \/ wait_stop_1(self)
                          \/ stop_1(self)

start_2(self) == /\ pc[self] = "start_2"
                 /\ \/ /\ active_P' = [active_P EXCEPT ![self] = TRUE]
                       /\ pc' = [pc EXCEPT ![self] = "snt_2"]
                    \/ /\ pc' = [pc EXCEPT ![self] = "listen_2"]
                       /\ UNCHANGED active_P
                 /\ UNCHANGED << q, msg_, active_, msg_P, msg_Pa, active_Pa, 
                                 msg, active >>

snt_2(self) == /\ pc[self] = "snt_2"
               /\ Len(q[<<self,(Succ(self))>>]) < K
               /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],self)]
               /\ pc' = [pc EXCEPT ![self] = "listen_2"]
               /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                               active_Pa, msg, active >>

listen_2(self) == /\ pc[self] = "listen_2"
                  /\ \E m \in 0..4:
                       /\ q[<<(Pred(self)),self>>] # <<>>
                       /\ Head(q[<<(Pred(self)),self>>]) = m
                       /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                       /\ msg_P' = [msg_P EXCEPT ![self] = m]
                  /\ IF msg_P'[self] = 0
                        THEN /\ pc' = [pc EXCEPT ![self] = "stop_2"]
                        ELSE /\ IF self = 2 /\ msg_P'[self] = 4
                                   THEN /\ pc' = [pc EXCEPT ![self] = "listen_2"]
                                   ELSE /\ IF msg_P'[self] = self
                                              THEN /\ IF active_P[self]
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "me_2"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "passive_stop_2"]
                                              ELSE /\ IF active_P[self] /\ msg_P'[self] < self
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "listen_2"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "forward_2"]
                  /\ UNCHANGED << msg_, active_, active_P, msg_Pa, active_Pa, 
                                  msg, active >>

forward_2(self) == /\ pc[self] = "forward_2"
                   /\ Len(q[<<self,(Succ(self))>>]) < K
                   /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],msg_P[self])]
                   /\ pc' = [pc EXCEPT ![self] = "listen_2"]
                   /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                   active_Pa, msg, active >>

me_2(self) == /\ pc[self] = "me_2"
              /\ Len(q[<<self,(Succ(self))>>]) < K
              /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
              /\ pc' = [pc EXCEPT ![self] = "wait_stop_2"]
              /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                              active_Pa, msg, active >>

passive_stop_2(self) == /\ pc[self] = "passive_stop_2"
                        /\ Len(q[<<self,(Succ(self))>>]) < K
                        /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                        /\ pc' = [pc EXCEPT ![self] = "wait_stop_2"]
                        /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                        active_Pa, msg, active >>

wait_stop_2(self) == /\ pc[self] = "wait_stop_2"
                     /\ q[<<(Pred(self)),self>>] # <<>>
                     /\ Head(q[<<(Pred(self)),self>>]) = 0
                     /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                     /\ pc' = [pc EXCEPT ![self] = "Done"]
                     /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                     active_Pa, msg, active >>

stop_2(self) == /\ pc[self] = "stop_2"
                /\ Len(q[<<self,(Succ(self))>>]) < K
                /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                active_Pa, msg, active >>

Participant_2(self) == start_2(self) \/ snt_2(self) \/ listen_2(self)
                          \/ forward_2(self) \/ me_2(self)
                          \/ passive_stop_2(self) \/ wait_stop_2(self)
                          \/ stop_2(self)

start_3(self) == /\ pc[self] = "start_3"
                 /\ \/ /\ active_Pa' = [active_Pa EXCEPT ![self] = TRUE]
                       /\ pc' = [pc EXCEPT ![self] = "snt_3"]
                    \/ /\ pc' = [pc EXCEPT ![self] = "listen_3"]
                       /\ UNCHANGED active_Pa
                 /\ UNCHANGED << q, msg_, active_, msg_P, active_P, msg_Pa, 
                                 msg, active >>

snt_3(self) == /\ pc[self] = "snt_3"
               /\ Len(q[<<self,(Succ(self))>>]) < K
               /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],self)]
               /\ pc' = [pc EXCEPT ![self] = "listen_3"]
               /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                               active_Pa, msg, active >>

listen_3(self) == /\ pc[self] = "listen_3"
                  /\ \E m \in 0..4:
                       /\ q[<<(Pred(self)),self>>] # <<>>
                       /\ Head(q[<<(Pred(self)),self>>]) = m
                       /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                       /\ msg_Pa' = [msg_Pa EXCEPT ![self] = m]
                  /\ IF msg_Pa'[self] = 0
                        THEN /\ pc' = [pc EXCEPT ![self] = "stop_3"]
                        ELSE /\ IF self = 2 /\ msg_Pa'[self] = 4
                                   THEN /\ pc' = [pc EXCEPT ![self] = "listen_3"]
                                   ELSE /\ IF msg_Pa'[self] = self
                                              THEN /\ IF active_Pa[self]
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "me_3"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "passive_stop_3"]
                                              ELSE /\ IF active_Pa[self] /\ msg_Pa'[self] < self
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "listen_3"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "forward_3"]
                  /\ UNCHANGED << msg_, active_, msg_P, active_P, active_Pa, 
                                  msg, active >>

forward_3(self) == /\ pc[self] = "forward_3"
                   /\ Len(q[<<self,(Succ(self))>>]) < K
                   /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],msg_Pa[self])]
                   /\ pc' = [pc EXCEPT ![self] = "listen_3"]
                   /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                   active_Pa, msg, active >>

me_3(self) == /\ pc[self] = "me_3"
              /\ Len(q[<<self,(Succ(self))>>]) < K
              /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
              /\ pc' = [pc EXCEPT ![self] = "wait_stop_3"]
              /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                              active_Pa, msg, active >>

passive_stop_3(self) == /\ pc[self] = "passive_stop_3"
                        /\ Len(q[<<self,(Succ(self))>>]) < K
                        /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                        /\ pc' = [pc EXCEPT ![self] = "wait_stop_3"]
                        /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                        active_Pa, msg, active >>

wait_stop_3(self) == /\ pc[self] = "wait_stop_3"
                     /\ q[<<(Pred(self)),self>>] # <<>>
                     /\ Head(q[<<(Pred(self)),self>>]) = 0
                     /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                     /\ pc' = [pc EXCEPT ![self] = "Done"]
                     /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                     active_Pa, msg, active >>

stop_3(self) == /\ pc[self] = "stop_3"
                /\ Len(q[<<self,(Succ(self))>>]) < K
                /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                active_Pa, msg, active >>

Participant_3(self) == start_3(self) \/ snt_3(self) \/ listen_3(self)
                          \/ forward_3(self) \/ me_3(self)
                          \/ passive_stop_3(self) \/ wait_stop_3(self)
                          \/ stop_3(self)

start_4(self) == /\ pc[self] = "start_4"
                 /\ \/ /\ active' = [active EXCEPT ![self] = TRUE]
                       /\ pc' = [pc EXCEPT ![self] = "snt_4"]
                    \/ /\ pc' = [pc EXCEPT ![self] = "listen_4"]
                       /\ UNCHANGED active
                 /\ UNCHANGED << q, msg_, active_, msg_P, active_P, msg_Pa, 
                                 active_Pa, msg >>

snt_4(self) == /\ pc[self] = "snt_4"
               /\ Len(q[<<self,(Succ(self))>>]) < K
               /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],self)]
               /\ pc' = [pc EXCEPT ![self] = "listen_4"]
               /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                               active_Pa, msg, active >>

listen_4(self) == /\ pc[self] = "listen_4"
                  /\ \E m \in 0..4:
                       /\ q[<<(Pred(self)),self>>] # <<>>
                       /\ Head(q[<<(Pred(self)),self>>]) = m
                       /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                       /\ msg' = [msg EXCEPT ![self] = m]
                  /\ IF msg'[self] = 0
                        THEN /\ pc' = [pc EXCEPT ![self] = "stop_4"]
                        ELSE /\ IF self = 2 /\ msg'[self] = 4
                                   THEN /\ pc' = [pc EXCEPT ![self] = "listen_4"]
                                   ELSE /\ IF msg'[self] = self
                                              THEN /\ IF active[self]
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "me_4"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "passive_stop_4"]
                                              ELSE /\ IF active[self] /\ msg'[self] < self
                                                         THEN /\ pc' = [pc EXCEPT ![self] = "listen_4"]
                                                         ELSE /\ pc' = [pc EXCEPT ![self] = "forward_4"]
                  /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                  active_Pa, active >>

forward_4(self) == /\ pc[self] = "forward_4"
                   /\ Len(q[<<self,(Succ(self))>>]) < K
                   /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],msg[self])]
                   /\ pc' = [pc EXCEPT ![self] = "listen_4"]
                   /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                   active_Pa, msg, active >>

me_4(self) == /\ pc[self] = "me_4"
              /\ Len(q[<<self,(Succ(self))>>]) < K
              /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
              /\ pc' = [pc EXCEPT ![self] = "wait_stop_4"]
              /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                              active_Pa, msg, active >>

passive_stop_4(self) == /\ pc[self] = "passive_stop_4"
                        /\ Len(q[<<self,(Succ(self))>>]) < K
                        /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                        /\ pc' = [pc EXCEPT ![self] = "wait_stop_4"]
                        /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                        active_Pa, msg, active >>

wait_stop_4(self) == /\ pc[self] = "wait_stop_4"
                     /\ q[<<(Pred(self)),self>>] # <<>>
                     /\ Head(q[<<(Pred(self)),self>>]) = 0
                     /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                     /\ pc' = [pc EXCEPT ![self] = "Done"]
                     /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                     active_Pa, msg, active >>

stop_4(self) == /\ pc[self] = "stop_4"
                /\ Len(q[<<self,(Succ(self))>>]) < K
                /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << msg_, active_, msg_P, active_P, msg_Pa, 
                                active_Pa, msg, active >>

Participant_4(self) == start_4(self) \/ snt_4(self) \/ listen_4(self)
                          \/ forward_4(self) \/ me_4(self)
                          \/ passive_stop_4(self) \/ wait_stop_4(self)
                          \/ stop_4(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in {1}: Participant_1(self))
           \/ (\E self \in {2}: Participant_2(self))
           \/ (\E self \in {3}: Participant_3(self))
           \/ (\E self \in {4}: Participant_4(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in {1} : WF_vars(Participant_1(self))
        /\ \A self \in {2} : WF_vars(Participant_2(self))
        /\ \A self \in {3} : WF_vars(Participant_3(self))
        /\ \A self \in {4} : WF_vars(Participant_4(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 
SNT(n) == CASE n = 1 -> pc[n] = "snt_1" [] n = 2 -> pc[n] = "snt_2" [] n = 3 -> pc[n] = "snt_3" [] n = 4 -> pc[n] = "snt_4"
ME(n) == CASE n = 1 -> pc[n] = "me_1" [] n = 2 -> pc[n] = "me_2" [] n = 3 -> pc[n] = "me_3" [] n = 4 -> pc[n] = "me_4"

SingleLeader == [](Cardinality({n \in Nodes: ME(n)}) <= 1)
LeaderElected == (\E n \in Nodes: SNT(n)) ~> (\E n \in Nodes: ME(n))
MaxIdWins == SNT(4) ~> ME(4)
ProtocolFinishes == (\E n \in Nodes: SNT(n)) ~> (\A n \in Nodes: pc[n] = "Done")

=============
