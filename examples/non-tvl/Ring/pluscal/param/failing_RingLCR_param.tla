---------------- MODULE failing_RingLCR_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..4
Peers(n) == SelectSeq(<<1,2,3,4>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 4 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 4 ELSE n-1

\* LCR with a FIFO per link, transient send labels and all active/passive choices.
(* --algorithm failing_RingLCR_param {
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

  fair process (Participant \in Nodes)
  variables msg = 0, active = FALSE;
  {
  start:
    either { active := TRUE; goto snt; } or { goto listen; };
  snt:
    Send(Succ(self), self);
  listen:
    with (m \in 0..4) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop; }
    else if (self = 2 /\ msg = 4) { goto listen; }
    else if (msg = self) {
      if (active) { goto me; } else { goto passive_stop; };
    } else if (active /\ msg < self) { goto listen; }
    else { goto forward; };
  forward:
    Send(Succ(self),msg); goto listen;
  me:
    Send(Succ(self),0); goto wait_stop;
  passive_stop:
    Send(Succ(self),0);
  wait_stop:
    Receive(Pred(self),0); goto Done;
  stop:
    Send(Succ(self),0); goto Done;
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "fffca78b" /\ chksum(tla) = "390dc379")
VARIABLES pc, q, msg, active

vars == << pc, q, msg, active >>

ProcSet == (Nodes)

Init == (* Global variables *)
        /\ q = [edge \in Links |-> <<>>]
        (* Process Participant *)
        /\ msg = [self \in Nodes |-> 0]
        /\ active = [self \in Nodes |-> FALSE]
        /\ pc = [self \in ProcSet |-> "start"]

start(self) == /\ pc[self] = "start"
               /\ \/ /\ active' = [active EXCEPT ![self] = TRUE]
                     /\ pc' = [pc EXCEPT ![self] = "snt"]
                  \/ /\ pc' = [pc EXCEPT ![self] = "listen"]
                     /\ UNCHANGED active
               /\ UNCHANGED << q, msg >>

snt(self) == /\ pc[self] = "snt"
             /\ Len(q[<<self,(Succ(self))>>]) < K
             /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],self)]
             /\ pc' = [pc EXCEPT ![self] = "listen"]
             /\ UNCHANGED << msg, active >>

listen(self) == /\ pc[self] = "listen"
                /\ \E m \in 0..4:
                     /\ q[<<(Pred(self)),self>>] # <<>>
                     /\ Head(q[<<(Pred(self)),self>>]) = m
                     /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                     /\ msg' = [msg EXCEPT ![self] = m]
                /\ IF msg'[self] = 0
                      THEN /\ pc' = [pc EXCEPT ![self] = "stop"]
                      ELSE /\ IF self = 2 /\ msg'[self] = 4
                                 THEN /\ pc' = [pc EXCEPT ![self] = "listen"]
                                 ELSE /\ IF msg'[self] = self
                                            THEN /\ IF active[self]
                                                       THEN /\ pc' = [pc EXCEPT ![self] = "me"]
                                                       ELSE /\ pc' = [pc EXCEPT ![self] = "passive_stop"]
                                            ELSE /\ IF active[self] /\ msg'[self] < self
                                                       THEN /\ pc' = [pc EXCEPT ![self] = "listen"]
                                                       ELSE /\ pc' = [pc EXCEPT ![self] = "forward"]
                /\ UNCHANGED active

forward(self) == /\ pc[self] = "forward"
                 /\ Len(q[<<self,(Succ(self))>>]) < K
                 /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],msg[self])]
                 /\ pc' = [pc EXCEPT ![self] = "listen"]
                 /\ UNCHANGED << msg, active >>

me(self) == /\ pc[self] = "me"
            /\ Len(q[<<self,(Succ(self))>>]) < K
            /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
            /\ pc' = [pc EXCEPT ![self] = "wait_stop"]
            /\ UNCHANGED << msg, active >>

passive_stop(self) == /\ pc[self] = "passive_stop"
                      /\ Len(q[<<self,(Succ(self))>>]) < K
                      /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
                      /\ pc' = [pc EXCEPT ![self] = "wait_stop"]
                      /\ UNCHANGED << msg, active >>

wait_stop(self) == /\ pc[self] = "wait_stop"
                   /\ q[<<(Pred(self)),self>>] # <<>>
                   /\ Head(q[<<(Pred(self)),self>>]) = 0
                   /\ q' = [q EXCEPT ![<<(Pred(self)),self>>] = Tail(q[<<(Pred(self)),self>>])]
                   /\ pc' = [pc EXCEPT ![self] = "Done"]
                   /\ UNCHANGED << msg, active >>

stop(self) == /\ pc[self] = "stop"
              /\ Len(q[<<self,(Succ(self))>>]) < K
              /\ q' = [q EXCEPT ![<<self,(Succ(self))>>] = Append(q[<<self,(Succ(self))>>],0)]
              /\ pc' = [pc EXCEPT ![self] = "Done"]
              /\ UNCHANGED << msg, active >>

Participant(self) == start(self) \/ snt(self) \/ listen(self)
                        \/ forward(self) \/ me(self) \/ passive_stop(self)
                        \/ wait_stop(self) \/ stop(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Nodes: Participant(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Nodes : WF_vars(Participant(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 
SNT(n) == pc[n] = "snt"
ME(n) == pc[n] = "me"

SingleLeader == [](Cardinality({n \in Nodes: ME(n)}) <= 1)
LeaderElected == (\E n \in Nodes: SNT(n)) ~> (\E n \in Nodes: ME(n))
MaxIdWins == SNT(4) ~> ME(4)
ProtocolFinishes == (\E n \in Nodes: SNT(n)) ~> (\A n \in Nodes: pc[n] = "Done")

=============
