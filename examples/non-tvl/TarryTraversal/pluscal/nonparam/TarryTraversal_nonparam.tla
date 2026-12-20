---------------- MODULE TarryTraversal_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == {"A", "B", "C", "D"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Neighbours == [n \in Nodes |->
  IF n \in {"A", "C"} THEN Nodes \ {n} ELSE {"A", "C"}]

(* --algorithm TarryTraversal_nonparam {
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

  fair process (Node_A = "A")
  variables parent_A = "", remaining_A = Neighbours["A"], target_A = "";
  {
  start_A:
    skip;

  explore_A:
    while (remaining_A # {}) {
      with (n \in remaining_A) {
        target_A := n;
        remaining_A := remaining_A \ {n};
      };
    send_token_A:
      Send("A", target_A, "TOK");
    await_return_A:
      with (src \in Neighbours["A"]) {
        Receive("A", src, "TOK");
      };
    };
  return_to_parent_A:
    skip;

  decide_A:
    skip;
  }

  fair process (Node_B = "B")
  variables parent_B = "", remaining_B = Neighbours["B"], target_B = "";
  {
  start_B:
    skip;
    first_token_B:
      with (n \in remaining_B) {
        Receive("B", n, "TOK");
        parent_B := n;
        remaining_B := remaining_B \ {n};
      };
  explore_B:
    while (remaining_B # {}) {
      with (n \in remaining_B) {
        target_B := n;
        remaining_B := remaining_B \ {n};
      };
    send_token_B:
      Send("B", target_B, "TOK");
    await_return_B:
      with (src \in Neighbours["B"]) {
        Receive("B", src, "TOK");
      };
    };
  return_to_parent_B:
    Send("B", parent_B, "TOK");
  }

  fair process (Node_C = "C")
  variables parent_C = "", remaining_C = Neighbours["C"], target_C = "";
  {
  start_C:
    skip;
    first_token_C:
      with (n \in remaining_C) {
        Receive("C", n, "TOK");
        parent_C := n;
        remaining_C := remaining_C \ {n};
      };
  explore_C:
    while (remaining_C # {}) {
      with (n \in remaining_C) {
        target_C := n;
        remaining_C := remaining_C \ {n};
      };
    send_token_C:
      Send("C", target_C, "TOK");
    await_return_C:
      with (src \in Neighbours["C"]) {
        Receive("C", src, "TOK");
      };
    };
  return_to_parent_C:
    Send("C", parent_C, "TOK");
  }

  fair process (Node_D = "D")
  variables parent_D = "", remaining_D = Neighbours["D"], target_D = "";
  {
  start_D:
    skip;
    first_token_D:
      with (n \in remaining_D) {
        Receive("D", n, "TOK");
        parent_D := n;
        remaining_D := remaining_D \ {n};
      };
  explore_D:
    while (remaining_D # {}) {
      with (n \in remaining_D) {
        target_D := n;
        remaining_D := remaining_D \ {n};
      };
    send_token_D:
      Send("D", target_D, "TOK");
    await_return_D:
      with (src \in Neighbours["D"]) {
        Receive("D", src, "TOK");
      };
    };
  return_to_parent_D:
    Send("D", parent_D, "TOK");
  }

} *)
\* BEGIN TRANSLATION (chksum(pcal) = "71b3cccd" /\ chksum(tla) = "b480e940")
VARIABLES pc, q, parent_A, remaining_A, target_A, parent_B, remaining_B, 
          target_B, parent_C, remaining_C, target_C, parent_D, remaining_D, 
          target_D

vars == << pc, q, parent_A, remaining_A, target_A, parent_B, remaining_B, 
           target_B, parent_C, remaining_C, target_C, parent_D, remaining_D, 
           target_D >>

ProcSet == {"A"} \cup {"B"} \cup {"C"} \cup {"D"}

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Node_A *)
        /\ parent_A = ""
        /\ remaining_A = Neighbours["A"]
        /\ target_A = ""
        (* Process Node_B *)
        /\ parent_B = ""
        /\ remaining_B = Neighbours["B"]
        /\ target_B = ""
        (* Process Node_C *)
        /\ parent_C = ""
        /\ remaining_C = Neighbours["C"]
        /\ target_C = ""
        (* Process Node_D *)
        /\ parent_D = ""
        /\ remaining_D = Neighbours["D"]
        /\ target_D = ""
        /\ pc = [self \in ProcSet |-> CASE self = "A" -> "start_A"
                                        [] self = "B" -> "start_B"
                                        [] self = "C" -> "start_C"
                                        [] self = "D" -> "start_D"]

start_A == /\ pc["A"] = "start_A"
           /\ TRUE
           /\ pc' = [pc EXCEPT !["A"] = "explore_A"]
           /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                           remaining_B, target_B, parent_C, remaining_C, 
                           target_C, parent_D, remaining_D, target_D >>

explore_A == /\ pc["A"] = "explore_A"
             /\ IF remaining_A # {}
                   THEN /\ \E n \in remaining_A:
                             /\ target_A' = n
                             /\ remaining_A' = remaining_A \ {n}
                        /\ pc' = [pc EXCEPT !["A"] = "send_token_A"]
                   ELSE /\ pc' = [pc EXCEPT !["A"] = "return_to_parent_A"]
                        /\ UNCHANGED << remaining_A, target_A >>
             /\ UNCHANGED << q, parent_A, parent_B, remaining_B, target_B, 
                             parent_C, remaining_C, target_C, parent_D, 
                             remaining_D, target_D >>

send_token_A == /\ pc["A"] = "send_token_A"
                /\ Len(q[<<"A", target_A>>]) < K
                /\ q' = [q EXCEPT ![<<"A", target_A>>] = Append(q[<<"A", target_A>>], "TOK")]
                /\ pc' = [pc EXCEPT !["A"] = "await_return_A"]
                /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                remaining_B, target_B, parent_C, remaining_C, 
                                target_C, parent_D, remaining_D, target_D >>

await_return_A == /\ pc["A"] = "await_return_A"
                  /\ \E src \in Neighbours["A"]:
                       /\ Len(q[<<src, "A">>]) > 0
                       /\ Head(q[<<src, "A">>]) = "TOK"
                       /\ q' = [q EXCEPT ![<<src, "A">>] = Tail(q[<<src, "A">>])]
                  /\ pc' = [pc EXCEPT !["A"] = "explore_A"]
                  /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                  remaining_B, target_B, parent_C, remaining_C, 
                                  target_C, parent_D, remaining_D, target_D >>

return_to_parent_A == /\ pc["A"] = "return_to_parent_A"
                      /\ TRUE
                      /\ pc' = [pc EXCEPT !["A"] = "decide_A"]
                      /\ UNCHANGED << q, parent_A, remaining_A, target_A, 
                                      parent_B, remaining_B, target_B, 
                                      parent_C, remaining_C, target_C, 
                                      parent_D, remaining_D, target_D >>

decide_A == /\ pc["A"] = "decide_A"
            /\ TRUE
            /\ pc' = [pc EXCEPT !["A"] = "Done"]
            /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                            remaining_B, target_B, parent_C, remaining_C, 
                            target_C, parent_D, remaining_D, target_D >>

Node_A == start_A \/ explore_A \/ send_token_A \/ await_return_A
             \/ return_to_parent_A \/ decide_A

start_B == /\ pc["B"] = "start_B"
           /\ TRUE
           /\ pc' = [pc EXCEPT !["B"] = "first_token_B"]
           /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                           remaining_B, target_B, parent_C, remaining_C, 
                           target_C, parent_D, remaining_D, target_D >>

first_token_B == /\ pc["B"] = "first_token_B"
                 /\ \E n \in remaining_B:
                      /\ Len(q[<<n, "B">>]) > 0
                      /\ Head(q[<<n, "B">>]) = "TOK"
                      /\ q' = [q EXCEPT ![<<n, "B">>] = Tail(q[<<n, "B">>])]
                      /\ parent_B' = n
                      /\ remaining_B' = remaining_B \ {n}
                 /\ pc' = [pc EXCEPT !["B"] = "explore_B"]
                 /\ UNCHANGED << parent_A, remaining_A, target_A, target_B, 
                                 parent_C, remaining_C, target_C, parent_D, 
                                 remaining_D, target_D >>

explore_B == /\ pc["B"] = "explore_B"
             /\ IF remaining_B # {}
                   THEN /\ \E n \in remaining_B:
                             /\ target_B' = n
                             /\ remaining_B' = remaining_B \ {n}
                        /\ pc' = [pc EXCEPT !["B"] = "send_token_B"]
                   ELSE /\ pc' = [pc EXCEPT !["B"] = "return_to_parent_B"]
                        /\ UNCHANGED << remaining_B, target_B >>
             /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                             parent_C, remaining_C, target_C, parent_D, 
                             remaining_D, target_D >>

send_token_B == /\ pc["B"] = "send_token_B"
                /\ Len(q[<<"B", target_B>>]) < K
                /\ q' = [q EXCEPT ![<<"B", target_B>>] = Append(q[<<"B", target_B>>], "TOK")]
                /\ pc' = [pc EXCEPT !["B"] = "await_return_B"]
                /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                remaining_B, target_B, parent_C, remaining_C, 
                                target_C, parent_D, remaining_D, target_D >>

await_return_B == /\ pc["B"] = "await_return_B"
                  /\ \E src \in Neighbours["B"]:
                       /\ Len(q[<<src, "B">>]) > 0
                       /\ Head(q[<<src, "B">>]) = "TOK"
                       /\ q' = [q EXCEPT ![<<src, "B">>] = Tail(q[<<src, "B">>])]
                  /\ pc' = [pc EXCEPT !["B"] = "explore_B"]
                  /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                  remaining_B, target_B, parent_C, remaining_C, 
                                  target_C, parent_D, remaining_D, target_D >>

return_to_parent_B == /\ pc["B"] = "return_to_parent_B"
                      /\ Len(q[<<"B", parent_B>>]) < K
                      /\ q' = [q EXCEPT ![<<"B", parent_B>>] = Append(q[<<"B", parent_B>>], "TOK")]
                      /\ pc' = [pc EXCEPT !["B"] = "Done"]
                      /\ UNCHANGED << parent_A, remaining_A, target_A, 
                                      parent_B, remaining_B, target_B, 
                                      parent_C, remaining_C, target_C, 
                                      parent_D, remaining_D, target_D >>

Node_B == start_B \/ first_token_B \/ explore_B \/ send_token_B
             \/ await_return_B \/ return_to_parent_B

start_C == /\ pc["C"] = "start_C"
           /\ TRUE
           /\ pc' = [pc EXCEPT !["C"] = "first_token_C"]
           /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                           remaining_B, target_B, parent_C, remaining_C, 
                           target_C, parent_D, remaining_D, target_D >>

first_token_C == /\ pc["C"] = "first_token_C"
                 /\ \E n \in remaining_C:
                      /\ Len(q[<<n, "C">>]) > 0
                      /\ Head(q[<<n, "C">>]) = "TOK"
                      /\ q' = [q EXCEPT ![<<n, "C">>] = Tail(q[<<n, "C">>])]
                      /\ parent_C' = n
                      /\ remaining_C' = remaining_C \ {n}
                 /\ pc' = [pc EXCEPT !["C"] = "explore_C"]
                 /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                 remaining_B, target_B, target_C, parent_D, 
                                 remaining_D, target_D >>

explore_C == /\ pc["C"] = "explore_C"
             /\ IF remaining_C # {}
                   THEN /\ \E n \in remaining_C:
                             /\ target_C' = n
                             /\ remaining_C' = remaining_C \ {n}
                        /\ pc' = [pc EXCEPT !["C"] = "send_token_C"]
                   ELSE /\ pc' = [pc EXCEPT !["C"] = "return_to_parent_C"]
                        /\ UNCHANGED << remaining_C, target_C >>
             /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                             remaining_B, target_B, parent_C, parent_D, 
                             remaining_D, target_D >>

send_token_C == /\ pc["C"] = "send_token_C"
                /\ Len(q[<<"C", target_C>>]) < K
                /\ q' = [q EXCEPT ![<<"C", target_C>>] = Append(q[<<"C", target_C>>], "TOK")]
                /\ pc' = [pc EXCEPT !["C"] = "await_return_C"]
                /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                remaining_B, target_B, parent_C, remaining_C, 
                                target_C, parent_D, remaining_D, target_D >>

await_return_C == /\ pc["C"] = "await_return_C"
                  /\ \E src \in Neighbours["C"]:
                       /\ Len(q[<<src, "C">>]) > 0
                       /\ Head(q[<<src, "C">>]) = "TOK"
                       /\ q' = [q EXCEPT ![<<src, "C">>] = Tail(q[<<src, "C">>])]
                  /\ pc' = [pc EXCEPT !["C"] = "explore_C"]
                  /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                  remaining_B, target_B, parent_C, remaining_C, 
                                  target_C, parent_D, remaining_D, target_D >>

return_to_parent_C == /\ pc["C"] = "return_to_parent_C"
                      /\ Len(q[<<"C", parent_C>>]) < K
                      /\ q' = [q EXCEPT ![<<"C", parent_C>>] = Append(q[<<"C", parent_C>>], "TOK")]
                      /\ pc' = [pc EXCEPT !["C"] = "Done"]
                      /\ UNCHANGED << parent_A, remaining_A, target_A, 
                                      parent_B, remaining_B, target_B, 
                                      parent_C, remaining_C, target_C, 
                                      parent_D, remaining_D, target_D >>

Node_C == start_C \/ first_token_C \/ explore_C \/ send_token_C
             \/ await_return_C \/ return_to_parent_C

start_D == /\ pc["D"] = "start_D"
           /\ TRUE
           /\ pc' = [pc EXCEPT !["D"] = "first_token_D"]
           /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                           remaining_B, target_B, parent_C, remaining_C, 
                           target_C, parent_D, remaining_D, target_D >>

first_token_D == /\ pc["D"] = "first_token_D"
                 /\ \E n \in remaining_D:
                      /\ Len(q[<<n, "D">>]) > 0
                      /\ Head(q[<<n, "D">>]) = "TOK"
                      /\ q' = [q EXCEPT ![<<n, "D">>] = Tail(q[<<n, "D">>])]
                      /\ parent_D' = n
                      /\ remaining_D' = remaining_D \ {n}
                 /\ pc' = [pc EXCEPT !["D"] = "explore_D"]
                 /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                 remaining_B, target_B, parent_C, remaining_C, 
                                 target_C, target_D >>

explore_D == /\ pc["D"] = "explore_D"
             /\ IF remaining_D # {}
                   THEN /\ \E n \in remaining_D:
                             /\ target_D' = n
                             /\ remaining_D' = remaining_D \ {n}
                        /\ pc' = [pc EXCEPT !["D"] = "send_token_D"]
                   ELSE /\ pc' = [pc EXCEPT !["D"] = "return_to_parent_D"]
                        /\ UNCHANGED << remaining_D, target_D >>
             /\ UNCHANGED << q, parent_A, remaining_A, target_A, parent_B, 
                             remaining_B, target_B, parent_C, remaining_C, 
                             target_C, parent_D >>

send_token_D == /\ pc["D"] = "send_token_D"
                /\ Len(q[<<"D", target_D>>]) < K
                /\ q' = [q EXCEPT ![<<"D", target_D>>] = Append(q[<<"D", target_D>>], "TOK")]
                /\ pc' = [pc EXCEPT !["D"] = "await_return_D"]
                /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                remaining_B, target_B, parent_C, remaining_C, 
                                target_C, parent_D, remaining_D, target_D >>

await_return_D == /\ pc["D"] = "await_return_D"
                  /\ \E src \in Neighbours["D"]:
                       /\ Len(q[<<src, "D">>]) > 0
                       /\ Head(q[<<src, "D">>]) = "TOK"
                       /\ q' = [q EXCEPT ![<<src, "D">>] = Tail(q[<<src, "D">>])]
                  /\ pc' = [pc EXCEPT !["D"] = "explore_D"]
                  /\ UNCHANGED << parent_A, remaining_A, target_A, parent_B, 
                                  remaining_B, target_B, parent_C, remaining_C, 
                                  target_C, parent_D, remaining_D, target_D >>

return_to_parent_D == /\ pc["D"] = "return_to_parent_D"
                      /\ Len(q[<<"D", parent_D>>]) < K
                      /\ q' = [q EXCEPT ![<<"D", parent_D>>] = Append(q[<<"D", parent_D>>], "TOK")]
                      /\ pc' = [pc EXCEPT !["D"] = "Done"]
                      /\ UNCHANGED << parent_A, remaining_A, target_A, 
                                      parent_B, remaining_B, target_B, 
                                      parent_C, remaining_C, target_C, 
                                      parent_D, remaining_D, target_D >>

Node_D == start_D \/ first_token_D \/ explore_D \/ send_token_D
             \/ await_return_D \/ return_to_parent_D

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Node_A \/ Node_B \/ Node_C \/ Node_D
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ WF_vars(Node_A)
        /\ WF_vars(Node_B)
        /\ WF_vars(Node_C)
        /\ WF_vars(Node_D)

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

FinishingProperty == <> (\A n \in Nodes : pc[n] = "Done")

Correctness == [] (pc["A"] = "Done" => \A n \in Nodes \ {"A"} : pc[n] = "Done")

ValidityProperty == [] ((\A n \in Nodes : pc[n] = "Done") => (\A e \in Links : q[e] = <<>>))

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))

=============================================================================
