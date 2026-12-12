---------------- MODULE failing_ReliableBroadcastOnePhase_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..4
Peers(n) == SelectSeq(<<1,2,3,4>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 4 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 4 ELSE n-1

\* Four-actor FIFO counterpart of TVL One-Phase Reliable Broadcast.
(* --algorithm failing_ReliableBroadcastOnePhase_nonparam {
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

  fair process (Participant_2 \in {2})
  variables count = 0, index = 1;
  {
  choose_path_2:
    either { goto start_echo_2; } or { goto wait_echos_2; };
  start_echo_2:
    Receive(1,"INIT");
  send_first_2:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_2:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_2:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_2:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_3 \in {3})
  variables count = 0, index = 1;
  {
  choose_path_3:
    either { goto start_echo_3; } or { goto wait_echos_3; };
  start_echo_3:
    Receive(1,"INIT");
  send_first_3:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_3:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_3:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_3:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_4 \in {4})
  variables count = 0, index = 1;
  {
  choose_path_4:
    either { goto start_echo_4; } or { goto wait_echos_4; };
  start_echo_4:
    Receive(1,"INIT");
  send_first_4:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_4:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_4:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_4:
    while (index <= 3) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "e9b10322" /\ chksum(tla) = "3e829d36")
\* Process variable count of process Sender at line 25 col 13 changed to count_
\* Process variable count of process Participant_2 at line 50 col 13 changed to count_P
\* Process variable index of process Participant_2 at line 50 col 24 changed to index_
\* Process variable count of process Participant_3 at line 82 col 13 changed to count_Pa
\* Process variable index of process Participant_3 at line 82 col 24 changed to index_P
VARIABLES pc, q, count_, count_P, index_, count_Pa, index_P, count, index

vars == << pc, q, count_, count_P, index_, count_Pa, index_P, count, index >>

ProcSet == ({1}) \cup ({2}) \cup ({3}) \cup ({4})

Init == (* Global variables *)
        /\ q = [edge \in Links |-> <<>>]
        (* Process Sender *)
        /\ count_ = [self \in {1} |-> 0]
        (* Process Participant_2 *)
        /\ count_P = [self \in {2} |-> 0]
        /\ index_ = [self \in {2} |-> 1]
        (* Process Participant_3 *)
        /\ count_Pa = [self \in {3} |-> 0]
        /\ index_P = [self \in {3} |-> 1]
        (* Process Participant_4 *)
        /\ count = [self \in {4} |-> 0]
        /\ index = [self \in {4} |-> 1]
        /\ pc = [self \in ProcSet |-> CASE self \in {1} -> "sender_choice"
                                        [] self \in {2} -> "choose_path_2"
                                        [] self \in {3} -> "choose_path_3"
                                        [] self \in {4} -> "choose_path_4"]

sender_choice(self) == /\ pc[self] = "sender_choice"
                       /\ \/ /\ pc' = [pc EXCEPT ![self] = "snt"]
                          \/ /\ pc' = [pc EXCEPT ![self] = "n_init"]
                       /\ UNCHANGED << q, count_, count_P, index_, count_Pa, 
                                       index_P, count, index >>

snt(self) == /\ pc[self] = "snt"
             /\ Len(q[<<self,2>>]) < K
             /\ q' = [q EXCEPT ![<<self,2>>] = Append(q[<<self,2>>],"INIT")]
             /\ pc' = [pc EXCEPT ![self] = "init3"]
             /\ UNCHANGED << count_, count_P, index_, count_Pa, index_P, count, 
                             index >>

init3(self) == /\ pc[self] = "init3"
               /\ Len(q[<<self,3>>]) < K
               /\ q' = [q EXCEPT ![<<self,3>>] = Append(q[<<self,3>>],"INIT")]
               /\ pc' = [pc EXCEPT ![self] = "init4"]
               /\ UNCHANGED << count_, count_P, index_, count_Pa, index_P, 
                               count, index >>

init4(self) == /\ pc[self] = "init4"
               /\ Len(q[<<self,4>>]) < K
               /\ q' = [q EXCEPT ![<<self,4>>] = Append(q[<<self,4>>],"INIT")]
               /\ pc' = [pc EXCEPT ![self] = "echo2"]
               /\ UNCHANGED << count_, count_P, index_, count_Pa, index_P, 
                               count, index >>

echo2(self) == /\ pc[self] = "echo2"
               /\ Len(q[<<self,2>>]) < K
               /\ q' = [q EXCEPT ![<<self,2>>] = Append(q[<<self,2>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "echo3"]
               /\ UNCHANGED << count_, count_P, index_, count_Pa, index_P, 
                               count, index >>

echo3(self) == /\ pc[self] = "echo3"
               /\ Len(q[<<self,3>>]) < K
               /\ q' = [q EXCEPT ![<<self,3>>] = Append(q[<<self,3>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "echo4"]
               /\ UNCHANGED << count_, count_P, index_, count_Pa, index_P, 
                               count, index >>

echo4(self) == /\ pc[self] = "echo4"
               /\ Len(q[<<self,4>>]) < K
               /\ q' = [q EXCEPT ![<<self,4>>] = Append(q[<<self,4>>],"ECHO")]
               /\ pc' = [pc EXCEPT ![self] = "wait_echo"]
               /\ UNCHANGED << count_, count_P, index_, count_Pa, index_P, 
                               count, index >>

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
                   /\ UNCHANGED << count_P, index_, count_Pa, index_P, count, 
                                   index >>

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
                /\ UNCHANGED << count_P, index_, count_Pa, index_P, count, 
                                index >>

Sender(self) == sender_choice(self) \/ snt(self) \/ init3(self)
                   \/ init4(self) \/ echo2(self) \/ echo3(self)
                   \/ echo4(self) \/ wait_echo(self) \/ n_init(self)

choose_path_2(self) == /\ pc[self] = "choose_path_2"
                       /\ \/ /\ pc' = [pc EXCEPT ![self] = "start_echo_2"]
                          \/ /\ pc' = [pc EXCEPT ![self] = "wait_echos_2"]
                       /\ UNCHANGED << q, count_, count_P, index_, count_Pa, 
                                       index_P, count, index >>

start_echo_2(self) == /\ pc[self] = "start_echo_2"
                      /\ q[<<1,self>>] # <<>>
                      /\ Head(q[<<1,self>>]) = "INIT"
                      /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                      /\ pc' = [pc EXCEPT ![self] = "send_first_2"]
                      /\ UNCHANGED << count_, count_P, index_, count_Pa, 
                                      index_P, count, index >>

send_first_2(self) == /\ pc[self] = "send_first_2"
                      /\ IF index_[self] <= 3
                            THEN /\ Len(q[<<self,(Peers(self)[index_[self]])>>]) < K
                                 /\ q' = [q EXCEPT ![<<self,(Peers(self)[index_[self]])>>] = Append(q[<<self,(Peers(self)[index_[self]])>>],"ECHO")]
                                 /\ index_' = [index_ EXCEPT ![self] = index_[self]+1]
                                 /\ pc' = [pc EXCEPT ![self] = "send_first_2"]
                            ELSE /\ pc' = [pc EXCEPT ![self] = "wait_after_send_2"]
                                 /\ UNCHANGED << q, index_ >>
                      /\ UNCHANGED << count_, count_P, count_Pa, index_P, 
                                      count, index >>

wait_after_send_2(self) == /\ pc[self] = "wait_after_send_2"
                           /\ IF count_P[self] < 2
                                 THEN /\ \E n \in Nodes \ {self}:
                                           /\ q[<<n,self>>] # <<>>
                                           /\ Head(q[<<n,self>>]) = "ECHO"
                                           /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                                      /\ count_P' = [count_P EXCEPT ![self] = count_P[self] + 1]
                                      /\ pc' = [pc EXCEPT ![self] = "wait_after_send_2"]
                                 ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                      /\ UNCHANGED << q, count_P >>
                           /\ UNCHANGED << count_, index_, count_Pa, index_P, 
                                           count, index >>

wait_echos_2(self) == /\ pc[self] = "wait_echos_2"
                      /\ IF count_P[self] < 2
                            THEN /\ \/ /\ q[<<1,self>>] # <<>>
                                       /\ Head(q[<<1,self>>]) = "INIT"
                                       /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                                    \/ /\ \E n \in Nodes \ {self}:
                                            /\ q[<<n,self>>] # <<>>
                                            /\ Head(q[<<n,self>>]) = "ECHO"
                                            /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                                 /\ count_P' = [count_P EXCEPT ![self] = count_P[self]+1]
                                 /\ pc' = [pc EXCEPT ![self] = "wait_echos_2"]
                            ELSE /\ pc' = [pc EXCEPT ![self] = "send_last_2"]
                                 /\ UNCHANGED << q, count_P >>
                      /\ UNCHANGED << count_, index_, count_Pa, index_P, count, 
                                      index >>

send_last_2(self) == /\ pc[self] = "send_last_2"
                     /\ IF index_[self] <= 3
                           THEN /\ Len(q[<<self,(Peers(self)[index_[self]])>>]) < K
                                /\ q' = [q EXCEPT ![<<self,(Peers(self)[index_[self]])>>] = Append(q[<<self,(Peers(self)[index_[self]])>>],"ECHO")]
                                /\ index_' = [index_ EXCEPT ![self] = index_[self]+1]
                                /\ pc' = [pc EXCEPT ![self] = "send_last_2"]
                           ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                /\ UNCHANGED << q, index_ >>
                     /\ UNCHANGED << count_, count_P, count_Pa, index_P, count, 
                                     index >>

Participant_2(self) == choose_path_2(self) \/ start_echo_2(self)
                          \/ send_first_2(self) \/ wait_after_send_2(self)
                          \/ wait_echos_2(self) \/ send_last_2(self)

choose_path_3(self) == /\ pc[self] = "choose_path_3"
                       /\ \/ /\ pc' = [pc EXCEPT ![self] = "start_echo_3"]
                          \/ /\ pc' = [pc EXCEPT ![self] = "wait_echos_3"]
                       /\ UNCHANGED << q, count_, count_P, index_, count_Pa, 
                                       index_P, count, index >>

start_echo_3(self) == /\ pc[self] = "start_echo_3"
                      /\ q[<<1,self>>] # <<>>
                      /\ Head(q[<<1,self>>]) = "INIT"
                      /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                      /\ pc' = [pc EXCEPT ![self] = "send_first_3"]
                      /\ UNCHANGED << count_, count_P, index_, count_Pa, 
                                      index_P, count, index >>

send_first_3(self) == /\ pc[self] = "send_first_3"
                      /\ IF index_P[self] <= 3
                            THEN /\ Len(q[<<self,(Peers(self)[index_P[self]])>>]) < K
                                 /\ q' = [q EXCEPT ![<<self,(Peers(self)[index_P[self]])>>] = Append(q[<<self,(Peers(self)[index_P[self]])>>],"ECHO")]
                                 /\ index_P' = [index_P EXCEPT ![self] = index_P[self]+1]
                                 /\ pc' = [pc EXCEPT ![self] = "send_first_3"]
                            ELSE /\ pc' = [pc EXCEPT ![self] = "wait_after_send_3"]
                                 /\ UNCHANGED << q, index_P >>
                      /\ UNCHANGED << count_, count_P, index_, count_Pa, count, 
                                      index >>

wait_after_send_3(self) == /\ pc[self] = "wait_after_send_3"
                           /\ IF count_Pa[self] < 2
                                 THEN /\ \E n \in Nodes \ {self}:
                                           /\ q[<<n,self>>] # <<>>
                                           /\ Head(q[<<n,self>>]) = "ECHO"
                                           /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                                      /\ count_Pa' = [count_Pa EXCEPT ![self] = count_Pa[self] + 1]
                                      /\ pc' = [pc EXCEPT ![self] = "wait_after_send_3"]
                                 ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                      /\ UNCHANGED << q, count_Pa >>
                           /\ UNCHANGED << count_, count_P, index_, index_P, 
                                           count, index >>

wait_echos_3(self) == /\ pc[self] = "wait_echos_3"
                      /\ IF count_Pa[self] < 2
                            THEN /\ \/ /\ q[<<1,self>>] # <<>>
                                       /\ Head(q[<<1,self>>]) = "INIT"
                                       /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                                    \/ /\ \E n \in Nodes \ {self}:
                                            /\ q[<<n,self>>] # <<>>
                                            /\ Head(q[<<n,self>>]) = "ECHO"
                                            /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                                 /\ count_Pa' = [count_Pa EXCEPT ![self] = count_Pa[self]+1]
                                 /\ pc' = [pc EXCEPT ![self] = "wait_echos_3"]
                            ELSE /\ pc' = [pc EXCEPT ![self] = "send_last_3"]
                                 /\ UNCHANGED << q, count_Pa >>
                      /\ UNCHANGED << count_, count_P, index_, index_P, count, 
                                      index >>

send_last_3(self) == /\ pc[self] = "send_last_3"
                     /\ IF index_P[self] <= 3
                           THEN /\ Len(q[<<self,(Peers(self)[index_P[self]])>>]) < K
                                /\ q' = [q EXCEPT ![<<self,(Peers(self)[index_P[self]])>>] = Append(q[<<self,(Peers(self)[index_P[self]])>>],"ECHO")]
                                /\ index_P' = [index_P EXCEPT ![self] = index_P[self]+1]
                                /\ pc' = [pc EXCEPT ![self] = "send_last_3"]
                           ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                /\ UNCHANGED << q, index_P >>
                     /\ UNCHANGED << count_, count_P, index_, count_Pa, count, 
                                     index >>

Participant_3(self) == choose_path_3(self) \/ start_echo_3(self)
                          \/ send_first_3(self) \/ wait_after_send_3(self)
                          \/ wait_echos_3(self) \/ send_last_3(self)

choose_path_4(self) == /\ pc[self] = "choose_path_4"
                       /\ \/ /\ pc' = [pc EXCEPT ![self] = "start_echo_4"]
                          \/ /\ pc' = [pc EXCEPT ![self] = "wait_echos_4"]
                       /\ UNCHANGED << q, count_, count_P, index_, count_Pa, 
                                       index_P, count, index >>

start_echo_4(self) == /\ pc[self] = "start_echo_4"
                      /\ q[<<1,self>>] # <<>>
                      /\ Head(q[<<1,self>>]) = "INIT"
                      /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                      /\ pc' = [pc EXCEPT ![self] = "send_first_4"]
                      /\ UNCHANGED << count_, count_P, index_, count_Pa, 
                                      index_P, count, index >>

send_first_4(self) == /\ pc[self] = "send_first_4"
                      /\ IF index[self] <= 3
                            THEN /\ Len(q[<<self,(Peers(self)[index[self]])>>]) < K
                                 /\ q' = [q EXCEPT ![<<self,(Peers(self)[index[self]])>>] = Append(q[<<self,(Peers(self)[index[self]])>>],"ECHO")]
                                 /\ index' = [index EXCEPT ![self] = index[self]+1]
                                 /\ pc' = [pc EXCEPT ![self] = "send_first_4"]
                            ELSE /\ pc' = [pc EXCEPT ![self] = "wait_after_send_4"]
                                 /\ UNCHANGED << q, index >>
                      /\ UNCHANGED << count_, count_P, index_, count_Pa, 
                                      index_P, count >>

wait_after_send_4(self) == /\ pc[self] = "wait_after_send_4"
                           /\ IF count[self] < 2
                                 THEN /\ \E n \in Nodes \ {self}:
                                           /\ q[<<n,self>>] # <<>>
                                           /\ Head(q[<<n,self>>]) = "ECHO"
                                           /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                                      /\ count' = [count EXCEPT ![self] = count[self] + 1]
                                      /\ pc' = [pc EXCEPT ![self] = "wait_after_send_4"]
                                 ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                      /\ UNCHANGED << q, count >>
                           /\ UNCHANGED << count_, count_P, index_, count_Pa, 
                                           index_P, index >>

wait_echos_4(self) == /\ pc[self] = "wait_echos_4"
                      /\ IF count[self] < 2
                            THEN /\ \/ /\ q[<<1,self>>] # <<>>
                                       /\ Head(q[<<1,self>>]) = "INIT"
                                       /\ q' = [q EXCEPT ![<<1,self>>] = Tail(q[<<1,self>>])]
                                    \/ /\ \E n \in Nodes \ {self}:
                                            /\ q[<<n,self>>] # <<>>
                                            /\ Head(q[<<n,self>>]) = "ECHO"
                                            /\ q' = [q EXCEPT ![<<n,self>>] = Tail(q[<<n,self>>])]
                                 /\ count' = [count EXCEPT ![self] = count[self]+1]
                                 /\ pc' = [pc EXCEPT ![self] = "wait_echos_4"]
                            ELSE /\ pc' = [pc EXCEPT ![self] = "send_last_4"]
                                 /\ UNCHANGED << q, count >>
                      /\ UNCHANGED << count_, count_P, index_, count_Pa, 
                                      index_P, index >>

send_last_4(self) == /\ pc[self] = "send_last_4"
                     /\ IF index[self] <= 3
                           THEN /\ Len(q[<<self,(Peers(self)[index[self]])>>]) < K
                                /\ q' = [q EXCEPT ![<<self,(Peers(self)[index[self]])>>] = Append(q[<<self,(Peers(self)[index[self]])>>],"ECHO")]
                                /\ index' = [index EXCEPT ![self] = index[self]+1]
                                /\ pc' = [pc EXCEPT ![self] = "send_last_4"]
                           ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                /\ UNCHANGED << q, index >>
                     /\ UNCHANGED << count_, count_P, index_, count_Pa, 
                                     index_P, count >>

Participant_4(self) == choose_path_4(self) \/ start_echo_4(self)
                          \/ send_first_4(self) \/ wait_after_send_4(self)
                          \/ wait_echos_4(self) \/ send_last_4(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in {1}: Sender(self))
           \/ (\E self \in {2}: Participant_2(self))
           \/ (\E self \in {3}: Participant_3(self))
           \/ (\E self \in {4}: Participant_4(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in {1} : WF_vars(Sender(self))
        /\ \A self \in {2} : WF_vars(Participant_2(self))
        /\ \A self \in {3} : WF_vars(Participant_3(self))
        /\ \A self \in {4} : WF_vars(Participant_4(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

AnyEnd == \E n \in Nodes: pc[n] = "Done"
AllEnd == \A n \in Nodes: pc[n] = "Done"
Relay == AnyEnd ~> AllEnd
Correctness == (pc[1] = "snt") ~> AllEnd
Unforgeability == []((pc[1] = "n_init") => []( ~AnyEnd ))

=============
