---------------- MODULE RingLCR_param_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..12
Peers(n) == SelectSeq(<<1,2,3,4,5,6,7,8,9,10,11,12>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 12 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 12 ELSE n-1

\* LCR with a FIFO per link, transient send labels and all active/passive choices.
(* --algorithm RingLCR_param_x3 {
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
    with (m \in 0..12) { Receive(Pred(self),m); msg := m; };
    if (msg = 0) { goto stop; }
    else if (FALSE) { goto listen; }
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

\* BEGIN TRANSLATION
\* END TRANSLATION

SNT(n) == pc[n] = "snt"
ME(n) == pc[n] = "me"

SingleLeader == [](Cardinality({n \in Nodes: ME(n)}) <= 1)
LeaderElected == (\E n \in Nodes: SNT(n)) ~> (\E n \in Nodes: ME(n))
MaxIdWins == SNT(12) ~> ME(12)
ProtocolFinishes == (\E n \in Nodes: SNT(n)) ~> (\A n \in Nodes: pc[n] = "Done")

=============
