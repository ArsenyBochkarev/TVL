---------------- MODULE failing_ReliableBroadcastOnePhase_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..4
Peers(n) == SelectSeq(<<1,2,3,4>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 4 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 4 ELSE n-1

\* Four-actor FIFO counterpart of TVL One-Phase Reliable Broadcast.
(* --algorithm failing_ReliableBroadcastOnePhase_param {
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

  fair process (Sender \in {1})
  variables count = 0;
  {
  sender_choice:
    either { goto snt; } or { goto n_init; };
  snt:
    Send(2,"INIT");
  init3: Send(3,"INIT");
  init4: Send(4,"INIT");
  echo2: Send(2,"ECHO");
  echo3: Send(3,"ECHO");
  echo4: Send(4,"ECHO");
  wait_echo:
    while (count < 4) {
      with (n \in 2..4) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  n_init:
    while (count < 2) {
      with (n \in 2..4) { Receive(n,"ECHO"); };
      count := count + 1;
    };
  }

  fair process (Participant \in 2..4)
  variables count = 0, index = 1;
  {
  choose_path:
    either { goto start_echo; } or { goto wait_echos; };
  start_echo:
    Receive(1,"INIT");
  send_first:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "6fac345" /\ chksum(tla) = "a8970695")
\* Process variable count of process Sender at line 25 col 13 changed to count_
VARIABLES pc, q, count_, count, index

vars == << pc, q, count_, count, index >>

ProcSet == ({1}) \cup (2..4)

Init == (* Global variables *)
        /\ q = [edge \in Links |-> <<>>]
        (* Process Sender *)
        /\ count_ = [self \in {1} |-> 0]
        (* Process Participant *)
        /\ count = [self \in 2..4 |-> 0]
        /\ index = [self \in 2..4 |-> 1]
        /\ pc = [self \in ProcSet |-> CASE self \in {1} -> "sender_choice"
                                        [] self \in 2..4 -> "choose_path"]

sender_choice(self) == /\ pc[self] = "sender_choice"
                       /\ \/ /\ pc' = [pc EXCEPT ![self] = "snt"]
                          \/ /\ pc' = [pc EXCEPT ![self] = "n_init"]
                       /\ UNCHANGED << q, count_, count, index >>

snt(self) == /\ pc[self] = "snt"
             /\ Len(q[<<self,2>>]) < K
             /\ q' = [q EXCEPT ![<<self,2>>] = Append(q[<<self,2>>],"INIT")]
             /\ pc' = [pc EXCEPT ![self] = "init3"]
             /\ UNCHANGED << count_, count, index >>

init3(self) == /\ pc[self] = "init3"
               /\ Len(q[<<self,3>>]) < K
               /\ q' = [q EXCEPT ![<<self,3>>] = Append(q[<<self,3>>],"INIT")]
               /\ pc' = [pc EXCEPT ![self] = "init4"]
               /\ UNCHANGED << count_, count, index >>

init4(self) == /\ pc[self] = "init4"
               /\ Len(q[<<self,4>>]) < K
               /\ q' = [q EXCEPT ![<<self,4>>] = Append(q[<<self,4>>],"INIT")]
               /\ pc' = [pc EXCEPT ![self] = "echo2"]
               /\ UNCHANGED << count_, count, index >>

echo2(self) == /\ pc[self] = "echo2"
               /\ Len(q[<<self,2>>]) < K
               /\ q' = [q EXCEPT ![<<self,2>>] = Append(q[<<self,2>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "echo3"]
               /\ UNCHANGED << count_, count, index >>

echo3(self) == /\ pc[self] = "echo3"
               /\ Len(q[<<self,3>>]) < K
               /\ q' = [q EXCEPT ![<<self,3>>] = Append(q[<<self,3>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "echo4"]
               /\ UNCHANGED << count_, count, index >>

echo4(self) == /\ pc[self] = "echo4"
               /\ Len(q[<<self,4>>]) < K
               /\ q' = [q EXCEPT ![<<self,4>>] = Append(q[<<self,4>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "wait_echo"]
               /\ UNCHANGED << count_, count, index >>

wait_echo(self) == /\ pc[self] = "wait_echo"
                   /\ IF count_[self] < 4
                         THEN /\ \E n \in 2..4:
                                   /\ q[<<n,self>>] # <<>>
                                   /\ Head(q[<<n,self>>]) = "ECHO"
                                   /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                              /\ count_' = [count_ EXCEPT ![self] = count_[self] + 1]
                              /\ pc' = [pc EXCEPT ![self] = "wait_echo"]
                         ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                              /\ UNCHANGED << q, count_ >>
                   /\ UNCHANGED << count, index >>

n_init(self) == /\ pc[self] = "n_init"
                /\ IF count_[self] < 2
                      THEN /\ \E n \in 2..4:
                                /\ q[<<n,self>>] # <<>>
                                /\ Head(q[<<n,self>>]) = "ECHO"
                                /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                           /\ count_' = [count_ EXCEPT ![self] = count_[self] + 1]
                           /\ pc' = [pc EXCEPT ![self] = "n_init"]
                      ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                           /\ UNCHANGED << q, count_ >>
                /\ UNCHANGED << count, index >>

Sender(self) == sender_choice(self) \/ snt(self) \/ init3(self)
                   \/ init4(self) \/ echo2(self) \/ echo3(self)
                   \/ echo4(self) \/ wait_echo(self) \/ n_init(self)

choose_path(self) == /\ pc[self] = "choose_path"
                     /\ \/ /\ pc' = [pc EXCEPT ![self] = "start_echo"]
                        \/ /\ pc' = [pc EXCEPT ![self] = "wait_echos"]
                     /\ UNCHANGED << q, count_, count, index >>

start_echo(self) == /\ pc[self] = "start_echo"
                    /\ q[<<1,self>>] # <<>>
                    /\ Head(q[<<1,self>>]) = "INIT"
                    /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                    /\ pc' = [pc EXCEPT ![self] = "send_first"]
                    /\ UNCHANGED << count_, count, index >>

send_first(self) == /\ pc[self] = "send_first"
                    /\ IF index[self] <= 3
                          THEN /\ Len(q[<<self,(Peers(self)[index[self]])>>]) < K
                               /\ q' = [q EXCEPT ![<<self,(Peers(self)[index[self]])>>] = Append(q[<<self,(Peers(self)[index[self]])>>],"ECHO")]
                               /\ index' = [index EXCEPT ![self] = index[self]+1]
                               /\ pc' = [pc EXCEPT ![self] = "send_first"]
                          ELSE /\ pc' = [pc EXCEPT ![self] = "wait_after_send"]
                               /\ UNCHANGED << q, index >>
                    /\ UNCHANGED << count_, count >>

wait_after_send(self) == /\ pc[self] = "wait_after_send"
                         /\ IF count[self] < 2
                               THEN /\ \E n \in Nodes \ {self}:
                                         /\ q[<<n,self>>] # <<>>
                                         /\ Head(q[<<n,self>>]) = "ECHO"
                                         /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                                    /\ count' = [count EXCEPT ![self] = count[self] + 1]
                                    /\ pc' = [pc EXCEPT ![self] = "wait_after_send"]
                               ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                    /\ UNCHANGED << q, count >>
                         /\ UNCHANGED << count_, index >>

wait_echos(self) == /\ pc[self] = "wait_echos"
                    /\ IF count[self] < 2
                          THEN /\ \/ /\ q[<<1,self>>] # <<>>
                                     /\ Head(q[<<1,self>>]) = "INIT"
                                     /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                                  \/ /\ \E n \in Nodes \ {self}:
                                          /\ q[<<n,self>>] # <<>>
                                          /\ Head(q[<<n,self>>]) = "ECHO"
                                          /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                               /\ count' = [count EXCEPT ![self] = count[self]+1]
                               /\ pc' = [pc EXCEPT ![self] = "wait_echos"]
                          ELSE /\ pc' = [pc EXCEPT ![self] = "send_last"]
                               /\ UNCHANGED << q, count >>
                    /\ UNCHANGED << count_, index >>

send_last(self) == /\ pc[self] = "send_last"
                   /\ IF index[self] <= 3
                         THEN /\ Len(q[<<self,(Peers(self)[index[self]])>>]) < K
                              /\ q' = [q EXCEPT ![<<self,(Peers(self)[index[self]])>>] = Append(q[<<self,(Peers(self)[index[self]])>>],"ECHO")]
                              /\ index' = [index EXCEPT ![self] = index[self]+1]
                              /\ pc' = [pc EXCEPT ![self] = "send_last"]
                         ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                              /\ UNCHANGED << q, index >>
                   /\ UNCHANGED << count_, count >>

Participant(self) == choose_path(self) \/ start_echo(self)
                        \/ send_first(self) \/ wait_after_send(self)
                        \/ wait_echos(self) \/ send_last(self)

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

=============
