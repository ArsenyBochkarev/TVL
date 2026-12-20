---------------- MODULE TarryTraversal_param_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
N == 12
Nodes == 1..N
A == 1
C == (N \div 2) + 1
\* The cycle A-B1-B2-B3-B4-B5-C-D5-D4-D3-D2-D1-A has an extra edge between A and C.
Neighbours == [n \in Nodes |->
  {((n + N - 2) % N) + 1, (n % N) + 1} \cup (IF n \in {A, C} THEN {A, C} \ {n} ELSE {})]
Links == {e \in Nodes \X Nodes: e[2] \in Neighbours[e[1]]}

(* --algorithm TarryTraversal_param_x3 {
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
  variables parent = 0, remaining = Neighbours[self], target = 0;
  {
  start:
    if (self # A) {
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
    if (self # A) {
      Send(self, parent, "TOK");
      goto Done;
    };
  decide:
    skip;
  }
} *)

FinishingProperty == <> (\A n \in Nodes : pc[n] = "Done")

Correctness == [] (pc[A] = "Done" => \A n \in Nodes \ {A} : pc[n] = "Done")

ValidityProperty == [] ((\A n \in Nodes : pc[n] = "Done") => (\A e \in Links : q[e] = <<>>))

\* Each directed edge carries at most one token, so delivery is equivalent to recurring global emptiness.
MsgDeliveredProperty == []<>(\A e \in Links : q[e] = <<>>)

=============================================================================
