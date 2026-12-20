---------------- MODULE TreeWave_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == {"A", "B", "C"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm TreeWave_param {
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

  fair process (Leaf \in {"A", "C"}) {
  leaf_send:
    Send(self, "B", "TOK");
  leaf_receive:
    Receive(self, "B", "TOK");
  }

  fair process (Controller \in {"B"})
  variables first = "", second = "";
  {
  first_receive:
    with (n \in {"A", "C"}) {
      Receive(self, n, "TOK");
      first := n;
      second := IF n = "A" THEN "C" ELSE "A";
    };
  second_receive:
    Receive(self, second, "TOK");
  first_reply:
    Send(self, first, "TOK");
  second_reply:
    Send(self, second, "TOK");
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "e1266dd5" /\ chksum(tla) = "972e4213")
VARIABLES pc, q, first, second

vars == << pc, q, first, second >>

ProcSet == ({"A", "C"}) \cup ({"B"})

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Controller *)
        /\ first = [self \in {"B"} |-> ""]
        /\ second = [self \in {"B"} |-> ""]
        /\ pc = [self \in ProcSet |-> CASE self \in {"A", "C"} -> "leaf_send"
                                        [] self \in {"B"} -> "first_receive"]

leaf_send(self) == /\ pc[self] = "leaf_send"
                   /\ Len(q[<<self, "B">>]) < K
                   /\ q' = [q EXCEPT ![<<self, "B">>] = Append(q[<<self, "B">>], "TOK")]
                   /\ pc' = [pc EXCEPT ![self] = "leaf_receive"]
                   /\ UNCHANGED << first, second >>

leaf_receive(self) == /\ pc[self] = "leaf_receive"
                      /\ Len(q[<<"B", self>>]) > 0
                      /\ Head(q[<<"B", self>>]) = "TOK"
                      /\ q' = [q EXCEPT ![<<"B", self>>] = Tail(q[<<"B", self>>])]
                      /\ pc' = [pc EXCEPT ![self] = "Done"]
                      /\ UNCHANGED << first, second >>

Leaf(self) == leaf_send(self) \/ leaf_receive(self)

first_receive(self) == /\ pc[self] = "first_receive"
                       /\ \E n \in {"A", "C"}:
                            /\ Len(q[<<n, self>>]) > 0
                            /\ Head(q[<<n, self>>]) = "TOK"
                            /\ q' = [q EXCEPT ![<<n, self>>] = Tail(q[<<n, self>>])]
                            /\ first' = [first EXCEPT ![self] = n]
                            /\ second' = [second EXCEPT ![self] = IF n = "A" THEN "C" ELSE "A"]
                       /\ pc' = [pc EXCEPT ![self] = "second_receive"]

second_receive(self) == /\ pc[self] = "second_receive"
                        /\ Len(q[<<second[self], self>>]) > 0
                        /\ Head(q[<<second[self], self>>]) = "TOK"
                        /\ q' = [q EXCEPT ![<<second[self], self>>] = Tail(q[<<second[self], self>>])]
                        /\ pc' = [pc EXCEPT ![self] = "first_reply"]
                        /\ UNCHANGED << first, second >>

first_reply(self) == /\ pc[self] = "first_reply"
                     /\ Len(q[<<self, first[self]>>]) < K
                     /\ q' = [q EXCEPT ![<<self, first[self]>>] = Append(q[<<self, first[self]>>], "TOK")]
                     /\ pc' = [pc EXCEPT ![self] = "second_reply"]
                     /\ UNCHANGED << first, second >>

second_reply(self) == /\ pc[self] = "second_reply"
                      /\ Len(q[<<self, second[self]>>]) < K
                      /\ q' = [q EXCEPT ![<<self, second[self]>>] = Append(q[<<self, second[self]>>], "TOK")]
                      /\ pc' = [pc EXCEPT ![self] = "Done"]
                      /\ UNCHANGED << first, second >>

Controller(self) == first_receive(self) \/ second_receive(self)
                       \/ first_reply(self) \/ second_reply(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in {"A", "C"}: Leaf(self))
           \/ (\E self \in {"B"}: Controller(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in {"A", "C"} : WF_vars(Leaf(self))
        /\ \A self \in {"B"} : WF_vars(Controller(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))


FinishingProperty == <>(\A n \in Nodes: pc[n] = "Done")

ValidityProperty == []((\A n \in Nodes: pc[n] = "Done") => (\A e \in Links: q[e] = <<>>))
=============================================================================
