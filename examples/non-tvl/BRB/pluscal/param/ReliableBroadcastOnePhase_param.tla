---------------- MODULE ReliableBroadcastOnePhase_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..4
Peers(n) == SelectSeq(<<1,2,3,4>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 4 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 4 ELSE n-1

\* Four-actor FIFO counterpart of TVL One-Phase Reliable Broadcast.
(* --algorithm ReliableBroadcastOnePhase_param {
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
  echo2: Send(2,"ECHO");
  echo3: Send(3,"ECHO");
  echo4: Send(4,"ECHO");
  awaitFirst: Echo();
  awaitSecond: Echo(); goto Done;
  n_init: Echo();
  awaitInactiveSecond: Echo();
  }

  fair process (Participant \in 2..4) {
  chooseMode:
    either { goto awaitInit; } or { goto awaitOne; };
  awaitInit: Receive(1,"INIT");
  sendOne:   Send(Peers(self)[1],"ECHO");
  sendTwo:   Send(Peers(self)[2],"ECHO");
  sendThree: Send(Peers(self)[3],"ECHO");
  awaitOtherOne: Echo();
  awaitOtherTwo: Echo(); goto Done;
  awaitOne: InitOrEcho();
  awaitTwo: InitOrEcho();
  replyOne:   Send(Peers(self)[1],"ECHO");
  replyTwo:   Send(Peers(self)[2],"ECHO");
  replyThree: Send(Peers(self)[3],"ECHO");
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "386f8fdb" /\ chksum(tla) = "6d5df5a5")
VARIABLES pc, q

vars == << pc, q >>

ProcSet == ({1}) \cup (2..4)

Init == (* Global variables *)
        /\ q = [edge \in Links |-> <<>>]
        /\ pc = [self \in ProcSet |-> CASE self \in {1} -> "senderChoice"
                                        [] self \in 2..4 -> "chooseMode"]

senderChoice(self) == /\ pc[self] = "senderChoice"
                      /\ \/ /\ pc' = [pc EXCEPT ![self] = "snt"]
                         \/ /\ pc' = [pc EXCEPT ![self] = "n_init"]
                      /\ q' = q

snt(self) == /\ pc[self] = "snt"
             /\ Len(q[<<self,2>>]) < K
             /\ q' = [q EXCEPT ![<<self,2>>] = Append(q[<<self,2>>],"INIT")]
             /\ pc' = [pc EXCEPT ![self] = "init3"]

init3(self) == /\ pc[self] = "init3"
               /\ Len(q[<<self,3>>]) < K
               /\ q' = [q EXCEPT ![<<self,3>>] = Append(q[<<self,3>>],"INIT")]
               /\ pc' = [pc EXCEPT ![self] = "init4"]

init4(self) == /\ pc[self] = "init4"
               /\ Len(q[<<self,4>>]) < K
               /\ q' = [q EXCEPT ![<<self,4>>] = Append(q[<<self,4>>],"INIT")]
               /\ pc' = [pc EXCEPT ![self] = "echo2"]

echo2(self) == /\ pc[self] = "echo2"
               /\ Len(q[<<self,2>>]) < K
               /\ q' = [q EXCEPT ![<<self,2>>] = Append(q[<<self,2>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "echo3"]

echo3(self) == /\ pc[self] = "echo3"
               /\ Len(q[<<self,3>>]) < K
               /\ q' = [q EXCEPT ![<<self,3>>] = Append(q[<<self,3>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "echo4"]

echo4(self) == /\ pc[self] = "echo4"
               /\ Len(q[<<self,4>>]) < K
               /\ q' = [q EXCEPT ![<<self,4>>] = Append(q[<<self,4>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "awaitFirst"]

awaitFirst(self) == /\ pc[self] = "awaitFirst"
                    /\ \E n \in Nodes \ {self}:
                         /\ q[<<n,self>>] # <<>>
                         /\ Head(q[<<n,self>>]) = "ECHO"
                         /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                    /\ pc' = [pc EXCEPT ![self] = "awaitSecond"]

awaitSecond(self) == /\ pc[self] = "awaitSecond"
                     /\ \E n \in Nodes \ {self}:
                          /\ q[<<n,self>>] # <<>>
                          /\ Head(q[<<n,self>>]) = "ECHO"
                          /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                     /\ pc' = [pc EXCEPT ![self] = "Done"]

n_init(self) == /\ pc[self] = "n_init"
                /\ \E n \in Nodes \ {self}:
                     /\ q[<<n,self>>] # <<>>
                     /\ Head(q[<<n,self>>]) = "ECHO"
                     /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                /\ pc' = [pc EXCEPT ![self] = "awaitInactiveSecond"]

awaitInactiveSecond(self) == /\ pc[self] = "awaitInactiveSecond"
                             /\ \E n \in Nodes \ {self}:
                                  /\ q[<<n,self>>] # <<>>
                                  /\ Head(q[<<n,self>>]) = "ECHO"
                                  /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                             /\ pc' = [pc EXCEPT ![self] = "Done"]

Sender(self) == senderChoice(self) \/ snt(self) \/ init3(self)
                   \/ init4(self) \/ echo2(self) \/ echo3(self)
                   \/ echo4(self) \/ awaitFirst(self) \/ awaitSecond(self)
                   \/ n_init(self) \/ awaitInactiveSecond(self)

chooseMode(self) == /\ pc[self] = "chooseMode"
                    /\ \/ /\ pc' = [pc EXCEPT ![self] = "awaitInit"]
                       \/ /\ pc' = [pc EXCEPT ![self] = "awaitOne"]
                    /\ q' = q

awaitInit(self) == /\ pc[self] = "awaitInit"
                   /\ q[<<1,self>>] # <<>>
                   /\ Head(q[<<1,self>>]) = "INIT"
                   /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                   /\ pc' = [pc EXCEPT ![self] = "sendOne"]

sendOne(self) == /\ pc[self] = "sendOne"
                 /\ Len(q[<<self,(Peers(self)[1])>>]) < K
                 /\ q' = [q EXCEPT ![<<self,(Peers(self)[1])>>] = Append(q[<<self,(Peers(self)[1])>>],"ECHO")]
                 /\ pc' = [pc EXCEPT ![self] = "sendTwo"]

sendTwo(self) == /\ pc[self] = "sendTwo"
                 /\ Len(q[<<self,(Peers(self)[2])>>]) < K
                 /\ q' = [q EXCEPT ![<<self,(Peers(self)[2])>>] = Append(q[<<self,(Peers(self)[2])>>],"ECHO")]
                 /\ pc' = [pc EXCEPT ![self] = "sendThree"]

sendThree(self) == /\ pc[self] = "sendThree"
                   /\ Len(q[<<self,(Peers(self)[3])>>]) < K
                   /\ q' = [q EXCEPT ![<<self,(Peers(self)[3])>>] = Append(q[<<self,(Peers(self)[3])>>],"ECHO")]
                   /\ pc' = [pc EXCEPT ![self] = "awaitOtherOne"]

awaitOtherOne(self) == /\ pc[self] = "awaitOtherOne"
                       /\ \E n \in Nodes \ {self}:
                            /\ q[<<n,self>>] # <<>>
                            /\ Head(q[<<n,self>>]) = "ECHO"
                            /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                       /\ pc' = [pc EXCEPT ![self] = "awaitOtherTwo"]

awaitOtherTwo(self) == /\ pc[self] = "awaitOtherTwo"
                       /\ \E n \in Nodes \ {self}:
                            /\ q[<<n,self>>] # <<>>
                            /\ Head(q[<<n,self>>]) = "ECHO"
                            /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                       /\ pc' = [pc EXCEPT ![self] = "Done"]

awaitOne(self) == /\ pc[self] = "awaitOne"
                  /\ \E n \in Nodes \ {self}:
                       /\ q[<<n,self>>] # <<>>
                       /\ Head(q[<<n,self>>]) = "ECHO" \/ (n = 1 /\ Head(q[<<n,self>>]) = "INIT")
                       /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                  /\ pc' = [pc EXCEPT ![self] = "awaitTwo"]

awaitTwo(self) == /\ pc[self] = "awaitTwo"
                  /\ \E n \in Nodes \ {self}:
                       /\ q[<<n,self>>] # <<>>
                       /\ Head(q[<<n,self>>]) = "ECHO" \/ (n = 1 /\ Head(q[<<n,self>>]) = "INIT")
                       /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                  /\ pc' = [pc EXCEPT ![self] = "replyOne"]

replyOne(self) == /\ pc[self] = "replyOne"
                  /\ Len(q[<<self,(Peers(self)[1])>>]) < K
                  /\ q' = [q EXCEPT ![<<self,(Peers(self)[1])>>] = Append(q[<<self,(Peers(self)[1])>>],"ECHO")]
                  /\ pc' = [pc EXCEPT ![self] = "replyTwo"]

replyTwo(self) == /\ pc[self] = "replyTwo"
                  /\ Len(q[<<self,(Peers(self)[2])>>]) < K
                  /\ q' = [q EXCEPT ![<<self,(Peers(self)[2])>>] = Append(q[<<self,(Peers(self)[2])>>],"ECHO")]
                  /\ pc' = [pc EXCEPT ![self] = "replyThree"]

replyThree(self) == /\ pc[self] = "replyThree"
                    /\ Len(q[<<self,(Peers(self)[3])>>]) < K
                    /\ q' = [q EXCEPT ![<<self,(Peers(self)[3])>>] = Append(q[<<self,(Peers(self)[3])>>],"ECHO")]
                    /\ pc' = [pc EXCEPT ![self] = "Done"]

Participant(self) == chooseMode(self) \/ awaitInit(self) \/ sendOne(self)
                        \/ sendTwo(self) \/ sendThree(self)
                        \/ awaitOtherOne(self) \/ awaitOtherTwo(self)
                        \/ awaitOne(self) \/ awaitTwo(self)
                        \/ replyOne(self) \/ replyTwo(self)
                        \/ replyThree(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in {1}: Sender(self))
           \/ (\E self \in 2..4: Participant(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in {1} : WF_vars(Sender(self))
        /\ \A self \in 2..4 : WF_vars(Participant(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

AnyEnd == \E n \in Nodes: pc[n] = "Done"
AllEnd == \A n \in Nodes: pc[n] = "Done"
Relay == AnyEnd ~> AllEnd
Correctness == (pc[1] = "snt") ~> AllEnd
Unforgeability == []((pc[1] = "n_init") => []( ~AnyEnd ))

===============
