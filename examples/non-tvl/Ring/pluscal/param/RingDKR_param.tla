---------------- MODULE RingDKR_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == 1..4
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Succ(n) == IF n = 4 THEN 1 ELSE n + 1
Pred(n) == IF n = 1 THEN 4 ELSE n - 1

(* --algorithm RingDKR_param {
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

  fair process (Participant \in Nodes)
  variables msg = <<"", 0>>, first = 0;
  {
  initial_send:
    Send(self, Succ(self), <<"One", self>>);
  active:
    while (TRUE) {
      with (m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}) {
        Receive(self, Pred(self), m);
        msg := m;
      };
    classify:
      if (msg[1] = "Win") {
        if (msg[2] = self) {
        active_me:
          Send(self, Succ(self), msg);
          goto relay;
        } else {
        active_other:
          Send(self, Succ(self), msg);
          goto relay;
        };
      } else {
        if (msg[2] = self) {
        elected_me:
          Send(self, Succ(self), <<"Win", self>>);
          goto relay;
        } else {
          first := msg[2];
        forward_first:
          Send(self, Succ(self), <<"Two", first>>);
        second_receive:
          with (n \in Nodes) {
            Receive(self, Pred(self), <<"Two", n>>);
            msg := <<"Two", n>>;
          };
        compare:
          if (first > self /\ msg[2] < first) {
          new_candidate:
            Send(self, Succ(self), <<"One", first>>);
            if (first = 4) {
            await_maximum:
              Receive(self, Pred(self), <<"One", 4>>);
            announce_maximum:
              Send(self, Succ(self), <<"Win", 4>>);
              goto relay;
            };
          } else {
            goto relay;
          };
        };
      };
    };
  relay:
    while (TRUE) {
      with (m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}) {
        Receive(self, Pred(self), m);
        msg := m;
      };
    relay_classify:
      if (msg[1] = "Win" /\ msg[2] = self) {
      relay_me:
        Send(self, Succ(self), msg);
        goto Done;
      } else {
      relay_forward:
        Send(self, Succ(self), msg);
        if (msg[1] = "Win") { goto Done; };
      };
    };
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "22c96464" /\ chksum(tla) = "d1bff936")
VARIABLES pc, q, msg, first

vars == << pc, q, msg, first >>

ProcSet == (Nodes)

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Participant *)
        /\ msg = [self \in Nodes |-> <<"", 0>>]
        /\ first = [self \in Nodes |-> 0]
        /\ pc = [self \in ProcSet |-> "initial_send"]

initial_send(self) == /\ pc[self] = "initial_send"
                      /\ Len(q[<<self, (Succ(self))>>]) < K
                      /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], (<<"One", self>>))]
                      /\ pc' = [pc EXCEPT ![self] = "active"]
                      /\ UNCHANGED << msg, first >>

active(self) == /\ pc[self] = "active"
                /\ \E m \in {<<"One", n>> : n \in Nodes} \cup {<<"Win", n>> : n \in Nodes}:
                     /\ Len(q[<<(Pred(self)), self>>]) > 0
                     /\ Head(q[<<(Pred(self)), self>>]) = m
                     /\ q' = [q EXCEPT ![<<(Pred(self)), self>>] = Tail(q[<<(Pred(self)), self>>])]
                     /\ msg' = [msg EXCEPT ![self] = m]
                /\ pc' = [pc EXCEPT ![self] = "classify"]
                /\ first' = first

classify(self) == /\ pc[self] = "classify"
                  /\ IF msg[self][1] = "Win"
                        THEN /\ IF msg[self][2] = self
                                   THEN /\ pc' = [pc EXCEPT ![self] = "active_me"]
                                   ELSE /\ pc' = [pc EXCEPT ![self] = "active_other"]
                             /\ first' = first
                        ELSE /\ IF msg[self][2] = self
                                   THEN /\ pc' = [pc EXCEPT ![self] = "elected_me"]
                                        /\ first' = first
                                   ELSE /\ first' = [first EXCEPT ![self] = msg[self][2]]
                                        /\ pc' = [pc EXCEPT ![self] = "forward_first"]
                  /\ UNCHANGED << q, msg >>

active_me(self) == /\ pc[self] = "active_me"
                   /\ Len(q[<<self, (Succ(self))>>]) < K
                   /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], msg[self])]
                   /\ pc' = [pc EXCEPT ![self] = "relay"]
                   /\ UNCHANGED << msg, first >>

active_other(self) == /\ pc[self] = "active_other"
                      /\ Len(q[<<self, (Succ(self))>>]) < K
                      /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], msg[self])]
                      /\ pc' = [pc EXCEPT ![self] = "relay"]
                      /\ UNCHANGED << msg, first >>

elected_me(self) == /\ pc[self] = "elected_me"
                    /\ Len(q[<<self, (Succ(self))>>]) < K
                    /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], (<<"Win", self>>))]
                    /\ pc' = [pc EXCEPT ![self] = "relay"]
                    /\ UNCHANGED << msg, first >>

forward_first(self) == /\ pc[self] = "forward_first"
                       /\ Len(q[<<self, (Succ(self))>>]) < K
                       /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], (<<"Two", first[self]>>))]
                       /\ pc' = [pc EXCEPT ![self] = "second_receive"]
                       /\ UNCHANGED << msg, first >>

second_receive(self) == /\ pc[self] = "second_receive"
                        /\ \E n \in Nodes:
                             /\ Len(q[<<(Pred(self)), self>>]) > 0
                             /\ Head(q[<<(Pred(self)), self>>]) = (<<"Two", n>>)
                             /\ q' = [q EXCEPT ![<<(Pred(self)), self>>] = Tail(q[<<(Pred(self)), self>>])]
                             /\ msg' = [msg EXCEPT ![self] = <<"Two", n>>]
                        /\ pc' = [pc EXCEPT ![self] = "compare"]
                        /\ first' = first

compare(self) == /\ pc[self] = "compare"
                 /\ IF first[self] > self /\ msg[self][2] < first[self]
                       THEN /\ pc' = [pc EXCEPT ![self] = "new_candidate"]
                       ELSE /\ pc' = [pc EXCEPT ![self] = "relay"]
                 /\ UNCHANGED << q, msg, first >>

new_candidate(self) == /\ pc[self] = "new_candidate"
                       /\ Len(q[<<self, (Succ(self))>>]) < K
                       /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], (<<"One", first[self]>>))]
                       /\ IF first[self] = 4
                             THEN /\ pc' = [pc EXCEPT ![self] = "await_maximum"]
                             ELSE /\ pc' = [pc EXCEPT ![self] = "active"]
                       /\ UNCHANGED << msg, first >>

await_maximum(self) == /\ pc[self] = "await_maximum"
                       /\ Len(q[<<(Pred(self)), self>>]) > 0
                       /\ Head(q[<<(Pred(self)), self>>]) = (<<"One", 4>>)
                       /\ q' = [q EXCEPT ![<<(Pred(self)), self>>] = Tail(q[<<(Pred(self)), self>>])]
                       /\ pc' = [pc EXCEPT ![self] = "announce_maximum"]
                       /\ UNCHANGED << msg, first >>

announce_maximum(self) == /\ pc[self] = "announce_maximum"
                          /\ Len(q[<<self, (Succ(self))>>]) < K
                          /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], (<<"Win", 4>>))]
                          /\ pc' = [pc EXCEPT ![self] = "relay"]
                          /\ UNCHANGED << msg, first >>

relay(self) == /\ pc[self] = "relay"
               /\ \E m \in {<<k, n>> : k \in {"One", "Two", "Win"}, n \in Nodes}:
                    /\ Len(q[<<(Pred(self)), self>>]) > 0
                    /\ Head(q[<<(Pred(self)), self>>]) = m
                    /\ q' = [q EXCEPT ![<<(Pred(self)), self>>] = Tail(q[<<(Pred(self)), self>>])]
                    /\ msg' = [msg EXCEPT ![self] = m]
               /\ pc' = [pc EXCEPT ![self] = "relay_classify"]
               /\ first' = first

relay_classify(self) == /\ pc[self] = "relay_classify"
                        /\ IF msg[self][1] = "Win" /\ msg[self][2] = self
                              THEN /\ pc' = [pc EXCEPT ![self] = "relay_me"]
                              ELSE /\ pc' = [pc EXCEPT ![self] = "relay_forward"]
                        /\ UNCHANGED << q, msg, first >>

relay_me(self) == /\ pc[self] = "relay_me"
                  /\ Len(q[<<self, (Succ(self))>>]) < K
                  /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], msg[self])]
                  /\ pc' = [pc EXCEPT ![self] = "Done"]
                  /\ UNCHANGED << msg, first >>

relay_forward(self) == /\ pc[self] = "relay_forward"
                       /\ Len(q[<<self, (Succ(self))>>]) < K
                       /\ q' = [q EXCEPT ![<<self, (Succ(self))>>] = Append(q[<<self, (Succ(self))>>], msg[self])]
                       /\ IF msg[self][1] = "Win"
                             THEN /\ pc' = [pc EXCEPT ![self] = "Done"]
                             ELSE /\ pc' = [pc EXCEPT ![self] = "relay"]
                       /\ UNCHANGED << msg, first >>

Participant(self) == initial_send(self) \/ active(self) \/ classify(self)
                        \/ active_me(self) \/ active_other(self)
                        \/ elected_me(self) \/ forward_first(self)
                        \/ second_receive(self) \/ compare(self)
                        \/ new_candidate(self) \/ await_maximum(self)
                        \/ announce_maximum(self) \/ relay(self)
                        \/ relay_classify(self) \/ relay_me(self)
                        \/ relay_forward(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Nodes: Participant(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Nodes : WF_vars(Participant(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

SingleLeader == [](~((pc[1] = "relay_me") /\ (pc[2] = "relay_me")) /\ ~((pc[1] = "relay_me") /\ (pc[3] = "relay_me")) /\ ~((pc[1] = "relay_me") /\ (pc[4] = "relay_me")) /\ ~((pc[2] = "relay_me") /\ (pc[3] = "relay_me")) /\ ~((pc[2] = "relay_me") /\ (pc[4] = "relay_me")) /\ ~((pc[3] = "relay_me") /\ (pc[4] = "relay_me")))

LeaderElected == <>((pc[1] = "relay_me") \/ (pc[2] = "relay_me") \/ (pc[3] = "relay_me") \/ (pc[4] = "relay_me"))

MaxIdIsLeader == <>(pc[4] = "relay_me")

ProtocolFinishes == <>(\A n \in Nodes: pc[n] = "Done")
=============================================================================
