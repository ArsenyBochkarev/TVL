---------------- MODULE TarryTraversal_nonparam_x3 ----------------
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

(* --algorithm TarryTraversal_nonparam_x3 {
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

  fair process (Node_A = A)
  variables parent_A = 0, remaining_A = Neighbours[A], target_A = 0;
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
      Send(A, target_A, "TOK");
    await_return_A:
      with (src \in Neighbours[A]) {
        Receive(A, src, "TOK");
      };
    };
  return_to_parent_A:
    skip;

  decide_A:
    skip;
  }

  fair process (Node_B1 = 2)
  variables parent_B1 = 0, remaining_B1 = Neighbours[2], target_B1 = 0;
  {
  start_B1:
    skip;
    first_token_B1:
      with (n \in remaining_B1) {
        Receive(2, n, "TOK");
        parent_B1 := n;
        remaining_B1 := remaining_B1 \ {n};
      };
  explore_B1:
    while (remaining_B1 # {}) {
      with (n \in remaining_B1) {
        target_B1 := n;
        remaining_B1 := remaining_B1 \ {n};
      };
    send_token_B1:
      Send(2, target_B1, "TOK");
    await_return_B1:
      with (src \in Neighbours[2]) {
        Receive(2, src, "TOK");
      };
    };
  return_to_parent_B1:
    Send(2, parent_B1, "TOK");
  }

  fair process (Node_B2 = 3)
  variables parent_B2 = 0, remaining_B2 = Neighbours[3], target_B2 = 0;
  {
  start_B2:
    skip;
    first_token_B2:
      with (n \in remaining_B2) {
        Receive(3, n, "TOK");
        parent_B2 := n;
        remaining_B2 := remaining_B2 \ {n};
      };
  explore_B2:
    while (remaining_B2 # {}) {
      with (n \in remaining_B2) {
        target_B2 := n;
        remaining_B2 := remaining_B2 \ {n};
      };
    send_token_B2:
      Send(3, target_B2, "TOK");
    await_return_B2:
      with (src \in Neighbours[3]) {
        Receive(3, src, "TOK");
      };
    };
  return_to_parent_B2:
    Send(3, parent_B2, "TOK");
  }

  fair process (Node_B3 = 4)
  variables parent_B3 = 0, remaining_B3 = Neighbours[4], target_B3 = 0;
  {
  start_B3:
    skip;
    first_token_B3:
      with (n \in remaining_B3) {
        Receive(4, n, "TOK");
        parent_B3 := n;
        remaining_B3 := remaining_B3 \ {n};
      };
  explore_B3:
    while (remaining_B3 # {}) {
      with (n \in remaining_B3) {
        target_B3 := n;
        remaining_B3 := remaining_B3 \ {n};
      };
    send_token_B3:
      Send(4, target_B3, "TOK");
    await_return_B3:
      with (src \in Neighbours[4]) {
        Receive(4, src, "TOK");
      };
    };
  return_to_parent_B3:
    Send(4, parent_B3, "TOK");
  }

  fair process (Node_B4 = 5)
  variables parent_B4 = 0, remaining_B4 = Neighbours[5], target_B4 = 0;
  {
  start_B4:
    skip;
    first_token_B4:
      with (n \in remaining_B4) {
        Receive(5, n, "TOK");
        parent_B4 := n;
        remaining_B4 := remaining_B4 \ {n};
      };
  explore_B4:
    while (remaining_B4 # {}) {
      with (n \in remaining_B4) {
        target_B4 := n;
        remaining_B4 := remaining_B4 \ {n};
      };
    send_token_B4:
      Send(5, target_B4, "TOK");
    await_return_B4:
      with (src \in Neighbours[5]) {
        Receive(5, src, "TOK");
      };
    };
  return_to_parent_B4:
    Send(5, parent_B4, "TOK");
  }

  fair process (Node_B5 = 6)
  variables parent_B5 = 0, remaining_B5 = Neighbours[6], target_B5 = 0;
  {
  start_B5:
    skip;
    first_token_B5:
      with (n \in remaining_B5) {
        Receive(6, n, "TOK");
        parent_B5 := n;
        remaining_B5 := remaining_B5 \ {n};
      };
  explore_B5:
    while (remaining_B5 # {}) {
      with (n \in remaining_B5) {
        target_B5 := n;
        remaining_B5 := remaining_B5 \ {n};
      };
    send_token_B5:
      Send(6, target_B5, "TOK");
    await_return_B5:
      with (src \in Neighbours[6]) {
        Receive(6, src, "TOK");
      };
    };
  return_to_parent_B5:
    Send(6, parent_B5, "TOK");
  }

  fair process (Node_C = C)
  variables parent_C = 0, remaining_C = Neighbours[C], target_C = 0;
  {
  start_C:
    skip;
    first_token_C:
      with (n \in remaining_C) {
        Receive(C, n, "TOK");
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
      Send(C, target_C, "TOK");
    await_return_C:
      with (src \in Neighbours[C]) {
        Receive(C, src, "TOK");
      };
    };
  return_to_parent_C:
    Send(C, parent_C, "TOK");
  }

  fair process (Node_D5 = 8)
  variables parent_D5 = 0, remaining_D5 = Neighbours[8], target_D5 = 0;
  {
  start_D5:
    skip;
    first_token_D5:
      with (n \in remaining_D5) {
        Receive(8, n, "TOK");
        parent_D5 := n;
        remaining_D5 := remaining_D5 \ {n};
      };
  explore_D5:
    while (remaining_D5 # {}) {
      with (n \in remaining_D5) {
        target_D5 := n;
        remaining_D5 := remaining_D5 \ {n};
      };
    send_token_D5:
      Send(8, target_D5, "TOK");
    await_return_D5:
      with (src \in Neighbours[8]) {
        Receive(8, src, "TOK");
      };
    };
  return_to_parent_D5:
    Send(8, parent_D5, "TOK");
  }

  fair process (Node_D4 = 9)
  variables parent_D4 = 0, remaining_D4 = Neighbours[9], target_D4 = 0;
  {
  start_D4:
    skip;
    first_token_D4:
      with (n \in remaining_D4) {
        Receive(9, n, "TOK");
        parent_D4 := n;
        remaining_D4 := remaining_D4 \ {n};
      };
  explore_D4:
    while (remaining_D4 # {}) {
      with (n \in remaining_D4) {
        target_D4 := n;
        remaining_D4 := remaining_D4 \ {n};
      };
    send_token_D4:
      Send(9, target_D4, "TOK");
    await_return_D4:
      with (src \in Neighbours[9]) {
        Receive(9, src, "TOK");
      };
    };
  return_to_parent_D4:
    Send(9, parent_D4, "TOK");
  }

  fair process (Node_D3 = 10)
  variables parent_D3 = 0, remaining_D3 = Neighbours[10], target_D3 = 0;
  {
  start_D3:
    skip;
    first_token_D3:
      with (n \in remaining_D3) {
        Receive(10, n, "TOK");
        parent_D3 := n;
        remaining_D3 := remaining_D3 \ {n};
      };
  explore_D3:
    while (remaining_D3 # {}) {
      with (n \in remaining_D3) {
        target_D3 := n;
        remaining_D3 := remaining_D3 \ {n};
      };
    send_token_D3:
      Send(10, target_D3, "TOK");
    await_return_D3:
      with (src \in Neighbours[10]) {
        Receive(10, src, "TOK");
      };
    };
  return_to_parent_D3:
    Send(10, parent_D3, "TOK");
  }

  fair process (Node_D2 = 11)
  variables parent_D2 = 0, remaining_D2 = Neighbours[11], target_D2 = 0;
  {
  start_D2:
    skip;
    first_token_D2:
      with (n \in remaining_D2) {
        Receive(11, n, "TOK");
        parent_D2 := n;
        remaining_D2 := remaining_D2 \ {n};
      };
  explore_D2:
    while (remaining_D2 # {}) {
      with (n \in remaining_D2) {
        target_D2 := n;
        remaining_D2 := remaining_D2 \ {n};
      };
    send_token_D2:
      Send(11, target_D2, "TOK");
    await_return_D2:
      with (src \in Neighbours[11]) {
        Receive(11, src, "TOK");
      };
    };
  return_to_parent_D2:
    Send(11, parent_D2, "TOK");
  }

  fair process (Node_D1 = 12)
  variables parent_D1 = 0, remaining_D1 = Neighbours[12], target_D1 = 0;
  {
  start_D1:
    skip;
    first_token_D1:
      with (n \in remaining_D1) {
        Receive(12, n, "TOK");
        parent_D1 := n;
        remaining_D1 := remaining_D1 \ {n};
      };
  explore_D1:
    while (remaining_D1 # {}) {
      with (n \in remaining_D1) {
        target_D1 := n;
        remaining_D1 := remaining_D1 \ {n};
      };
    send_token_D1:
      Send(12, target_D1, "TOK");
    await_return_D1:
      with (src \in Neighbours[12]) {
        Receive(12, src, "TOK");
      };
    };
  return_to_parent_D1:
    Send(12, parent_D1, "TOK");
  }

} *)

FinishingProperty == <> (\A n \in Nodes : pc[n] = "Done")

Correctness == [] (pc[A] = "Done" => \A n \in Nodes \ {A} : pc[n] = "Done")

ValidityProperty == [] ((\A n \in Nodes : pc[n] = "Done") => (\A e \in Links : q[e] = <<>>))

\* Each directed edge carries at most one token, so delivery is equivalent to recurring global emptiness.
MsgDeliveredProperty == []<>(\A e \in Links : q[e] = <<>>)

=============================================================================
