---------------- MODULE ReliableBroadcastOnePhase_param_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..12
Peers(n) == SelectSeq(<<1,2,3,4,5,6,7,8,9,10,11,12>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 12 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 12 ELSE n-1

\* 12-actor FIFO counterpart of TVL One-Phase Reliable Broadcast.
(* --algorithm ReliableBroadcastOnePhase_param_x3 {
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

  macro Echo() {
    with (n \in Nodes \ {self}) {
      await q[<<n,self>>] # <<>>;
      await Head(q[<<n,self>>]) = "ECHO";
      q[<<n,self>>] := Tail(q[<<n,self>>]);
    };
  }
  macro InitOrEcho() {
    with (n \in Nodes \ {self}) {
      await q[<<n,self>>] # <<>>;
      await Head(q[<<n,self>>]) = "ECHO" \/ (n = 1 /\ Head(q[<<n,self>>]) = "INIT");
      q[<<n,self>>] := Tail(q[<<n,self>>]);
    };
  }

  fair process (Sender \in {1}) {
  senderChoice:
    either { goto snt; } or { goto n_init; };
  snt:   Send(2,"INIT");
  init3: Send(3,"INIT");
  init4: Send(4,"INIT");
  init5: Send(5,"INIT");
  init6: Send(6,"INIT");
  init7: Send(7,"INIT");
  init8: Send(8,"INIT");
  init9: Send(9,"INIT");
  init10: Send(10,"INIT");
  init11: Send(11,"INIT");
  init12: Send(12,"INIT");
  echo2: Send(2,"ECHO");
  echo3: Send(3,"ECHO");
  echo4: Send(4,"ECHO");
  echo5: Send(5,"ECHO");
  echo6: Send(6,"ECHO");
  echo7: Send(7,"ECHO");
  echo8: Send(8,"ECHO");
  echo9: Send(9,"ECHO");
  echo10: Send(10,"ECHO");
  echo11: Send(11,"ECHO");
  echo12: Send(12,"ECHO");
  awaitFirst: Echo();
  awaitSecond: Echo(); goto Done;
  n_init: Echo();
  awaitInactiveSecond: Echo();
  }

  fair process (Participant \in 2..12) {
  chooseMode:
    either { goto awaitInit; } or { goto awaitOne; };
  awaitInit: Receive(1,"INIT");
  send1:   Send(Peers(self)[1],"ECHO");
  send2:   Send(Peers(self)[2],"ECHO");
  send3: Send(Peers(self)[3],"ECHO");
  send4: Send(Peers(self)[4],"ECHO");
  send5: Send(Peers(self)[5],"ECHO");
  send6: Send(Peers(self)[6],"ECHO");
  send7: Send(Peers(self)[7],"ECHO");
  send8: Send(Peers(self)[8],"ECHO");
  send9: Send(Peers(self)[9],"ECHO");
  send10: Send(Peers(self)[10],"ECHO");
  send11: Send(Peers(self)[11],"ECHO");
  awaitOtherOne: Echo();
  awaitOtherTwo: Echo(); goto Done;
  awaitOne: InitOrEcho();
  awaitTwo: InitOrEcho();
  reply1:   Send(Peers(self)[1],"ECHO");
  reply2:   Send(Peers(self)[2],"ECHO");
  reply3: Send(Peers(self)[3],"ECHO");
  reply4: Send(Peers(self)[4],"ECHO");
  reply5: Send(Peers(self)[5],"ECHO");
  reply6: Send(Peers(self)[6],"ECHO");
  reply7: Send(Peers(self)[7],"ECHO");
  reply8: Send(Peers(self)[8],"ECHO");
  reply9: Send(Peers(self)[9],"ECHO");
  reply10: Send(Peers(self)[10],"ECHO");
  reply11: Send(Peers(self)[11],"ECHO");
  }
} *)

AnyEnd == \E n \in Nodes: pc[n] = "Done"
AllEnd == \A n \in Nodes: pc[n] = "Done"
Relay == AnyEnd ~> AllEnd
Correctness == (pc[1] = "snt") ~> AllEnd
Unforgeability == []((pc[1] = "n_init") => []( ~AnyEnd ))

===============
