---------------- MODULE TarryTraversal_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == {"A", "B", "C", "D"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}
Neighbours == [n \in Nodes |->
  IF n \in {"A", "C"} THEN Nodes \ {n} ELSE {"A", "C"}]

(* --algorithm TarryTraversal_param {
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
  variables parent = "", remaining = Neighbours[self], target = "";
  {
  start:
    if (self # "A") {
    first_token:
      with (n \in remaining) {
        Receive(self, n, "TOK");
        parent := n;
        remaining := remaining \ {n};
      };
    };
  explore:
    while (remaining # {}) {
      with (n \in remaining) {
        target := n;
        remaining := remaining \ {n};
      };
    send_token:
      Send(self, target, "TOK");
    await_return:
      with (src \in Neighbours[self]) {
        Receive(self, src, "TOK");
      };
    };
  return_to_parent:
    if (self # "A") {
      Send(self, parent, "TOK");
      goto Done;
    };
  decide:
    skip;
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "3bbcd9d1" /\ chksum(tla) = "27bbfe77")
VARIABLES pc, q, parent, remaining, target

vars == << pc, q, parent, remaining, target >>

ProcSet == (Nodes)

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Node *)
        /\ parent = [self \in Nodes |-> ""]
        /\ remaining = [self \in Nodes |-> Neighbours[self]]
        /\ target = [self \in Nodes |-> ""]
        /\ pc = [self \in ProcSet |-> "start"]

start(self) == /\ pc[self] = "start"
               /\ IF self # "A"
                     THEN /\ pc' = [pc EXCEPT ![self] = "first_token"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "explore"]
               /\ UNCHANGED << q, parent, remaining, target >>

first_token(self) == /\ pc[self] = "first_token"
                     /\ \E n \in remaining[self]:
                          /\ Len(q[<<n, self>>]) > 0
                          /\ Head(q[<<n, self>>]) = "TOK"
                          /\ q' = [q EXCEPT ![<<n, self>>] = Tail(q[<<n, self>>])]
                          /\ parent' = [parent EXCEPT ![self] = n]
                          /\ remaining' = [remaining EXCEPT ![self] = remaining[self] \ {n}]
                     /\ pc' = [pc EXCEPT ![self] = "explore"]
                     /\ UNCHANGED target

explore(self) == /\ pc[self] = "explore"
                 /\ IF remaining[self] # {}
                       THEN /\ \E n \in remaining[self]:
                                 /\ target' = [target EXCEPT ![self] = n]
                                 /\ remaining' = [remaining EXCEPT ![self] = remaining[self] \ {n}]
                            /\ pc' = [pc EXCEPT ![self] = "send_token"]
                       ELSE /\ pc' = [pc EXCEPT ![self] = "return_to_parent"]
                            /\ UNCHANGED << remaining, target >>
                 /\ UNCHANGED << q, parent >>

send_token(self) == /\ pc[self] = "send_token"
                    /\ Len(q[<<self, target[self]>>]) < K
                    /\ q' = [q EXCEPT ![<<self, target[self]>>] = Append(q[<<self, target[self]>>], "TOK")]
                    /\ pc' = [pc EXCEPT ![self] = "await_return"]
                    /\ UNCHANGED << parent, remaining, target >>

await_return(self) == /\ pc[self] = "await_return"
                      /\ \E src \in Neighbours[self]:
                           /\ Len(q[<<src, self>>]) > 0
                           /\ Head(q[<<src, self>>]) = "TOK"
                           /\ q' = [q EXCEPT ![<<src, self>>] = Tail(q[<<src, self>>])]
                      /\ pc' = [pc EXCEPT ![self] = "explore"]
                      /\ UNCHANGED << parent, remaining, target >>

return_to_parent(self) == /\ pc[self] = "return_to_parent"
                          /\ IF self # "A"
                                THEN /\ Len(q[<<self, parent[self]>>]) < K
                                     /\ q' = [q EXCEPT ![<<self, parent[self]>>] = Append(q[<<self, parent[self]>>], "TOK")]
                                     /\ pc' = [pc EXCEPT ![self] = "Done"]
                                ELSE /\ pc' = [pc EXCEPT ![self] = "decide"]
                                     /\ q' = q
                          /\ UNCHANGED << parent, remaining, target >>

decide(self) == /\ pc[self] = "decide"
                /\ TRUE
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << q, parent, remaining, target >>

Node(self) == start(self) \/ first_token(self) \/ explore(self)
                 \/ send_token(self) \/ await_return(self)
                 \/ return_to_parent(self) \/ decide(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Nodes: Node(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in Nodes : WF_vars(Node(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

FinishingProperty == <> (\A n \in Nodes : pc[n] = "Done")

Correctness == [] (pc["A"] = "Done" => \A n \in Nodes \ {"A"} : pc[n] = "Done")

ValidityProperty == [] ((\A n \in Nodes : pc[n] = "Done") => (\A e \in Links : q[e] = <<>>))

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))

=============================================================================
