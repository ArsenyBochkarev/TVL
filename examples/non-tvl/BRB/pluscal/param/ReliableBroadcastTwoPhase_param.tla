---------------- MODULE ReliableBroadcastTwoPhase_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..4
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm ReliableBroadcastTwoPhase_param {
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

  fair process (Node \in Nodes)
  variables targets = <<>>, out = "", j = 1, count = 0;
  {
  start:
    if (self = 1) {
      targets := <<2, 3, 4>>;
    send_init:
      while (j <= Len(targets)) {
        Send(self, targets[j], "INIT");
        j := j + 1;
      };
    };
  choose_path:
    either {
      if (self # 1) {
      receive_init:
        Receive(self, 1, "INIT");
        out := "ECHO";
        goto broadcast_echo;
      } else { goto echo_phase; };
    } or {
      goto vote_fallback;
    };
  broadcast_echo:
    targets := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # self);
    j := 1;
  send_echo:
    while (j <= Len(targets)) {
      Send(self, targets[j], out);
      j := j + 1;
    };
  echo_phase:
    count := 0;
  collect_echo:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(self, n, "ECHO"); };
      count := count + 1;
    };
    out := "VOTE";
    goto broadcast_vote;
  broadcast_vote:
    targets := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # self);
    j := 1;
  send_vote:
    while (j <= Len(targets)) {
      Send(self, targets[j], out);
      j := j + 1;
    };
    count := 0;
  collect_vote:
    while (count < 2) {
      with (n \in Nodes \ {self}) { Receive(self, n, "VOTE"); };
      count := count + 1;
    };
    goto Done;
  vote_fallback:
    with (n \in Nodes \ {self}) { Receive(self, n, "VOTE"); };
  fallback_loop:
    while (TRUE) {
      with (n \in Nodes \ {self}) { Receive(self, n, "VOTE"); };
    fallback_broadcast:
      targets := SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # self);
      j := 1;
    fallback_send:
      while (j <= Len(targets)) {
        Send(self, targets[j], "VOTE");
        j := j + 1;
      };
      if (self # 1) { goto Done; };
    };
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "767db3e" /\ chksum(tla) = "5f3febf6")
VARIABLES pc, q, targets, out, j, count

vars == << pc, q, targets, out, j, count >>

ProcSet == (Nodes)

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Node *)
        /\ targets = [self \in Nodes |-> <<>>]
        /\ out = [self \in Nodes |-> ""]
        /\ j = [self \in Nodes |-> 1]
        /\ count = [self \in Nodes |-> 0]
        /\ pc = [self \in ProcSet |-> "start"]

start(self) == /\ pc[self] = "start"
               /\ IF self = 1
                     THEN /\ targets' = [targets EXCEPT ![self] = <<2, 3, 4>>]
                          /\ pc' = [pc EXCEPT ![self] = "send_init"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "choose_path"]
                          /\ UNCHANGED targets
               /\ UNCHANGED << q, out, j, count >>

send_init(self) == /\ pc[self] = "send_init"
                   /\ IF j[self] <= Len(targets[self])
                         THEN /\ Len(q[<<self, (targets[self][j[self]])>>]) < K
                              /\ q' = [q EXCEPT ![<<self, (targets[self][j[self]])>>] = Append(q[<<self, (targets[self][j[self]])>>], "INIT")]
                              /\ j' = [j EXCEPT ![self] = j[self] + 1]
                              /\ pc' = [pc EXCEPT ![self] = "send_init"]
                         ELSE /\ pc' = [pc EXCEPT ![self] = "choose_path"]
                              /\ UNCHANGED << q, j >>
                   /\ UNCHANGED << targets, out, count >>

choose_path(self) == /\ pc[self] = "choose_path"
                     /\ \/ /\ IF self # 1
                                 THEN /\ pc' = [pc EXCEPT ![self] = "receive_init"]
                                 ELSE /\ pc' = [pc EXCEPT ![self] = "echo_phase"]
                        \/ /\ pc' = [pc EXCEPT ![self] = "vote_fallback"]
                     /\ UNCHANGED << q, targets, out, j, count >>

receive_init(self) == /\ pc[self] = "receive_init"
                      /\ Len(q[<<1, self>>]) > 0
                      /\ Head(q[<<1, self>>]) = "INIT"
                      /\ q' = [q EXCEPT ![<<1, self>>] = Tail(q[<<1, self>>])]
                      /\ out' = [out EXCEPT ![self] = "ECHO"]
                      /\ pc' = [pc EXCEPT ![self] = "broadcast_echo"]
                      /\ UNCHANGED << targets, j, count >>

broadcast_echo(self) == /\ pc[self] = "broadcast_echo"
                        /\ targets' = [targets EXCEPT ![self] = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # self)]
                        /\ j' = [j EXCEPT ![self] = 1]
                        /\ pc' = [pc EXCEPT ![self] = "send_echo"]
                        /\ UNCHANGED << q, out, count >>

send_echo(self) == /\ pc[self] = "send_echo"
                   /\ IF j[self] <= Len(targets[self])
                         THEN /\ Len(q[<<self, (targets[self][j[self]])>>]) < K
                              /\ q' = [q EXCEPT ![<<self, (targets[self][j[self]])>>] = Append(q[<<self, (targets[self][j[self]])>>], out[self])]
                              /\ j' = [j EXCEPT ![self] = j[self] + 1]
                              /\ pc' = [pc EXCEPT ![self] = "send_echo"]
                         ELSE /\ pc' = [pc EXCEPT ![self] = "echo_phase"]
                              /\ UNCHANGED << q, j >>
                   /\ UNCHANGED << targets, out, count >>

echo_phase(self) == /\ pc[self] = "echo_phase"
                    /\ count' = [count EXCEPT ![self] = 0]
                    /\ pc' = [pc EXCEPT ![self] = "collect_echo"]
                    /\ UNCHANGED << q, targets, out, j >>

collect_echo(self) == /\ pc[self] = "collect_echo"
                      /\ IF count[self] < 2
                            THEN /\ \E n \in Nodes \ {self}:
                                      /\ Len(q[<<n, self>>]) > 0
                                      /\ Head(q[<<n, self>>]) = "ECHO"
                                      /\ q' = [q EXCEPT ![<<n, self>>] = Tail(q[<<n, self>>])]
                                 /\ count' = [count EXCEPT ![self] = count[self] + 1]
                                 /\ pc' = [pc EXCEPT ![self] = "collect_echo"]
                                 /\ out' = out
                            ELSE /\ out' = [out EXCEPT ![self] = "VOTE"]
                                 /\ pc' = [pc EXCEPT ![self] = "broadcast_vote"]
                                 /\ UNCHANGED << q, count >>
                      /\ UNCHANGED << targets, j >>

broadcast_vote(self) == /\ pc[self] = "broadcast_vote"
                        /\ targets' = [targets EXCEPT ![self] = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # self)]
                        /\ j' = [j EXCEPT ![self] = 1]
                        /\ pc' = [pc EXCEPT ![self] = "send_vote"]
                        /\ UNCHANGED << q, out, count >>

send_vote(self) == /\ pc[self] = "send_vote"
                   /\ IF j[self] <= Len(targets[self])
                         THEN /\ Len(q[<<self, (targets[self][j[self]])>>]) < K
                              /\ q' = [q EXCEPT ![<<self, (targets[self][j[self]])>>] = Append(q[<<self, (targets[self][j[self]])>>], out[self])]
                              /\ j' = [j EXCEPT ![self] = j[self] + 1]
                              /\ pc' = [pc EXCEPT ![self] = "send_vote"]
                              /\ count' = count
                         ELSE /\ count' = [count EXCEPT ![self] = 0]
                              /\ pc' = [pc EXCEPT ![self] = "collect_vote"]
                              /\ UNCHANGED << q, j >>
                   /\ UNCHANGED << targets, out >>

collect_vote(self) == /\ pc[self] = "collect_vote"
                      /\ IF count[self] < 2
                            THEN /\ \E n \in Nodes \ {self}:
                                      /\ Len(q[<<n, self>>]) > 0
                                      /\ Head(q[<<n, self>>]) = "VOTE"
                                      /\ q' = [q EXCEPT ![<<n, self>>] = Tail(q[<<n, self>>])]
                                 /\ count' = [count EXCEPT ![self] = count[self] + 1]
                                 /\ pc' = [pc EXCEPT ![self] = "collect_vote"]
                            ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                                 /\ UNCHANGED << q, count >>
                      /\ UNCHANGED << targets, out, j >>

vote_fallback(self) == /\ pc[self] = "vote_fallback"
                       /\ \E n \in Nodes \ {self}:
                            /\ Len(q[<<n, self>>]) > 0
                            /\ Head(q[<<n, self>>]) = "VOTE"
                            /\ q' = [q EXCEPT ![<<n, self>>] = Tail(q[<<n, self>>])]
                       /\ pc' = [pc EXCEPT ![self] = "fallback_loop"]
                       /\ UNCHANGED << targets, out, j, count >>

fallback_loop(self) == /\ pc[self] = "fallback_loop"
                       /\ \E n \in Nodes \ {self}:
                            /\ Len(q[<<n, self>>]) > 0
                            /\ Head(q[<<n, self>>]) = "VOTE"
                            /\ q' = [q EXCEPT ![<<n, self>>] = Tail(q[<<n, self>>])]
                       /\ pc' = [pc EXCEPT ![self] = "fallback_broadcast"]
                       /\ UNCHANGED << targets, out, j, count >>

fallback_broadcast(self) == /\ pc[self] = "fallback_broadcast"
                            /\ targets' = [targets EXCEPT ![self] = SelectSeq(<<1, 2, 3, 4>>, LAMBDA n: n # self)]
                            /\ j' = [j EXCEPT ![self] = 1]
                            /\ pc' = [pc EXCEPT ![self] = "fallback_send"]
                            /\ UNCHANGED << q, out, count >>

fallback_send(self) == /\ pc[self] = "fallback_send"
                       /\ IF j[self] <= Len(targets[self])
                             THEN /\ Len(q[<<self, (targets[self][j[self]])>>]) < K
                                  /\ q' = [q EXCEPT ![<<self, (targets[self][j[self]])>>] = Append(q[<<self, (targets[self][j[self]])>>], "VOTE")]
                                  /\ j' = [j EXCEPT ![self] = j[self] + 1]
                                  /\ pc' = [pc EXCEPT ![self] = "fallback_send"]
                             ELSE /\ IF self # 1
                                        THEN /\ pc' = [pc EXCEPT ![self] = "Done"]
                                        ELSE /\ pc' = [pc EXCEPT ![self] = "fallback_loop"]
                                  /\ UNCHANGED << q, j >>
                       /\ UNCHANGED << targets, out, count >>

Node(self) == start(self) \/ send_init(self) \/ choose_path(self)
                 \/ receive_init(self) \/ broadcast_echo(self)
                 \/ send_echo(self) \/ echo_phase(self)
                 \/ collect_echo(self) \/ broadcast_vote(self)
                 \/ send_vote(self) \/ collect_vote(self)
                 \/ vote_fallback(self) \/ fallback_loop(self)
                 \/ fallback_broadcast(self) \/ fallback_send(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Nodes: Node(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Nodes : WF_vars(Node(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

Agreement == (pc[1] = "Done") ~> (\A n \in {2,3,4}: pc[n] = "Done")
=============================================================================
