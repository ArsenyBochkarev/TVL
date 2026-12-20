---------------- MODULE ReliableBroadcastOnePhase_nonparam_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC
CONSTANT K
Nodes == 1..12
Peers(n) == SelectSeq(<<1,2,3,4,5,6,7,8,9,10,11,12>>, LAMBDA v: v # n)
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 12 THEN 1 ELSE n+1
Pred(n) == IF n = 1 THEN 12 ELSE n-1

\* 12-actor FIFO counterpart of TVL One-Phase Reliable Broadcast.
(* --algorithm ReliableBroadcastOnePhase_nonparam_x3 {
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
  wait_echo:
    while (count < 2) {
      with (n \in 2..12) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  n_init:
    while (count < 2) {
      with (n \in 2..12) { Receive(n,"ECHO"); };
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
    while (index <= 11) {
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
    while (index <= 11) {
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
    while (index <= 11) {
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
    while (index <= 11) {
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
    while (index <= 11) {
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
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_5 \in {5})
  variables count = 0, index = 1;
  {
  choose_path_5:
    either { goto start_echo_5; } or { goto wait_echos_5; };
  start_echo_5:
    Receive(1,"INIT");
  send_first_5:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_5:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_5:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_5:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_6 \in {6})
  variables count = 0, index = 1;
  {
  choose_path_6:
    either { goto start_echo_6; } or { goto wait_echos_6; };
  start_echo_6:
    Receive(1,"INIT");
  send_first_6:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_6:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_6:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_6:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_7 \in {7})
  variables count = 0, index = 1;
  {
  choose_path_7:
    either { goto start_echo_7; } or { goto wait_echos_7; };
  start_echo_7:
    Receive(1,"INIT");
  send_first_7:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_7:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_7:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_7:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_8 \in {8})
  variables count = 0, index = 1;
  {
  choose_path_8:
    either { goto start_echo_8; } or { goto wait_echos_8; };
  start_echo_8:
    Receive(1,"INIT");
  send_first_8:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_8:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_8:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_8:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_9 \in {9})
  variables count = 0, index = 1;
  {
  choose_path_9:
    either { goto start_echo_9; } or { goto wait_echos_9; };
  start_echo_9:
    Receive(1,"INIT");
  send_first_9:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_9:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_9:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_9:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_10 \in {10})
  variables count = 0, index = 1;
  {
  choose_path_10:
    either { goto start_echo_10; } or { goto wait_echos_10; };
  start_echo_10:
    Receive(1,"INIT");
  send_first_10:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_10:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_10:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_10:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_11 \in {11})
  variables count = 0, index = 1;
  {
  choose_path_11:
    either { goto start_echo_11; } or { goto wait_echos_11; };
  start_echo_11:
    Receive(1,"INIT");
  send_first_11:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_11:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_11:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_11:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }

  fair process (Participant_12 \in {12})
  variables count = 0, index = 1;
  {
  choose_path_12:
    either { goto start_echo_12; } or { goto wait_echos_12; };
  start_echo_12:
    Receive(1,"INIT");
  send_first_12:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  wait_after_send_12:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      count := count + 1;
    };
    goto Done;
  wait_echos_12:
    while (count < 2) {
      either {
        Receive(1,"INIT");
      } or {
        with (n \in Nodes \ {self}) { Receive(n,"ECHO"); };
      };
      count := count+1;
    };
  send_last_12:
    while (index <= 11) {
      Send(Peers(self)[index],"ECHO"); index := index+1;
    };
  }
} *)

AnyEnd == \E n \in Nodes: pc[n] = "Done"
AllEnd == \A n \in Nodes: pc[n] = "Done"
Relay == AnyEnd ~> AllEnd
Correctness == (pc[1] = "snt") ~> AllEnd
Unforgeability == []((pc[1] = "n_init") => []( ~AnyEnd ))

=============
