---------------- MODULE TreeWave_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == {"A", "B", "C"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm TreeWave_nonparam {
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

  fair process (Leaf_A = "A") {
  leaf_send_A:
    Send("A", "B", "TOK");
  leaf_receive_A:
    Receive("A", "B", "TOK");
  }

  fair process (Leaf_C = "C") {
  leaf_send_C:
    Send("C", "B", "TOK");
  leaf_receive_C:
    Receive("C", "B", "TOK");
  }

  fair process (Controller_B = "B")
  variables first_B = "", second_B = "";
  {
  first_receive_B:
    with (n \in {"A", "C"}) {
      Receive("B", n, "TOK");
      first_B := n;
      second_B := IF n = "A" THEN "C" ELSE "A";
    };
  second_receive_B:
    Receive("B", second_B, "TOK");
  first_reply_B:
    Send("B", first_B, "TOK");
  second_reply_B:
    Send("B", second_B, "TOK");
  }

} *)
\* BEGIN TRANSLATION (chksum(pcal) = "a6396c71" /\ chksum(tla) = "f1087041")
VARIABLES pc, q, first_B, second_B

vars == << pc, q, first_B, second_B >>

ProcSet == {"A"} \cup {"C"} \cup {"B"}

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Controller_B *)
        /\ first_B = ""
        /\ second_B = ""
        /\ pc = [self \in ProcSet |-> CASE self = "A" -> "leaf_send_A"
                                        [] self = "C" -> "leaf_send_C"
                                        [] self = "B" -> "first_receive_B"]

leaf_send_A == /\ pc["A"] = "leaf_send_A"
               /\ Len(q[<<"A", "B">>]) < K
               /\ q' = [q EXCEPT ![<<"A", "B">>] = Append(q[<<"A", "B">>], "TOK")]
               /\ pc' = [pc EXCEPT !["A"] = "leaf_receive_A"]
               /\ UNCHANGED << first_B, second_B >>

leaf_receive_A == /\ pc["A"] = "leaf_receive_A"
                  /\ Len(q[<<"B", "A">>]) > 0
                  /\ Head(q[<<"B", "A">>]) = "TOK"
                  /\ q' = [q EXCEPT ![<<"B", "A">>] = Tail(q[<<"B", "A">>])]
                  /\ pc' = [pc EXCEPT !["A"] = "Done"]
                  /\ UNCHANGED << first_B, second_B >>

Leaf_A == leaf_send_A \/ leaf_receive_A

leaf_send_C == /\ pc["C"] = "leaf_send_C"
               /\ Len(q[<<"C", "B">>]) < K
               /\ q' = [q EXCEPT ![<<"C", "B">>] = Append(q[<<"C", "B">>], "TOK")]
               /\ pc' = [pc EXCEPT !["C"] = "leaf_receive_C"]
               /\ UNCHANGED << first_B, second_B >>

leaf_receive_C == /\ pc["C"] = "leaf_receive_C"
                  /\ Len(q[<<"B", "C">>]) > 0
                  /\ Head(q[<<"B", "C">>]) = "TOK"
                  /\ q' = [q EXCEPT ![<<"B", "C">>] = Tail(q[<<"B", "C">>])]
                  /\ pc' = [pc EXCEPT !["C"] = "Done"]
                  /\ UNCHANGED << first_B, second_B >>

Leaf_C == leaf_send_C \/ leaf_receive_C

first_receive_B == /\ pc["B"] = "first_receive_B"
                   /\ \E n \in {"A", "C"}:
                        /\ Len(q[<<n, "B">>]) > 0
                        /\ Head(q[<<n, "B">>]) = "TOK"
                        /\ q' = [q EXCEPT ![<<n, "B">>] = Tail(q[<<n, "B">>])]
                        /\ first_B' = n
                        /\ second_B' = (IF n = "A" THEN "C" ELSE "A")
                   /\ pc' = [pc EXCEPT !["B"] = "second_receive_B"]

second_receive_B == /\ pc["B"] = "second_receive_B"
                    /\ Len(q[<<second_B, "B">>]) > 0
                    /\ Head(q[<<second_B, "B">>]) = "TOK"
                    /\ q' = [q EXCEPT ![<<second_B, "B">>] = Tail(q[<<second_B, "B">>])]
                    /\ pc' = [pc EXCEPT !["B"] = "first_reply_B"]
                    /\ UNCHANGED << first_B, second_B >>

first_reply_B == /\ pc["B"] = "first_reply_B"
                 /\ Len(q[<<"B", first_B>>]) < K
                 /\ q' = [q EXCEPT ![<<"B", first_B>>] = Append(q[<<"B", first_B>>], "TOK")]
                 /\ pc' = [pc EXCEPT !["B"] = "second_reply_B"]
                 /\ UNCHANGED << first_B, second_B >>

second_reply_B == /\ pc["B"] = "second_reply_B"
                  /\ Len(q[<<"B", second_B>>]) < K
                  /\ q' = [q EXCEPT ![<<"B", second_B>>] = Append(q[<<"B", second_B>>], "TOK")]
                  /\ pc' = [pc EXCEPT !["B"] = "Done"]
                  /\ UNCHANGED << first_B, second_B >>

Controller_B == first_receive_B \/ second_receive_B \/ first_reply_B
                   \/ second_reply_B

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Leaf_A \/ Leaf_C \/ Controller_B
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ WF_vars(Leaf_A)
        /\ WF_vars(Leaf_C)
        /\ WF_vars(Controller_B)

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))


FinishingProperty == <>(\A n \in Nodes: pc[n] = "Done")

ValidityProperty == []((\A n \in Nodes: pc[n] = "Done") => (\A e \in Links: q[e] = <<>>))
=============================================================================
