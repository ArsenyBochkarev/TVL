# TVL Language Description

## Program Structure
### `module`
Every TVL program begins with a module declaration.
```
module MyProtocol
```
Implementing module system is a TODO. Currently it is not used.

### `import`
Used to import definitions from other modules.
```
import OtherModule
import OtherModule.SomeActor
```
Implementing module system is a TODO. Currently it is not used.

### `actor`
An independent entity representing a single process or node in a distributed system. An actor can optionally declare which other actors it interacts with.
```
actor Sender interacts with Receiver {
    // actor behavior
}
```
Checking correctness of actors usage is a TODO. Currently it is not used.

### Actor families and specializations

`actors` declares an indexed family. For example, `actors [i in 1..3] R` declares three independent actors, `R[1]`, `R[2]` and `R[3]`. Each has its own program counter and queues. TVL substitutes the value of `i` into the body of each member before generating IR.

```
module Ring

actors [i in 1..3 cyclic] R {
    send Token[i] to R[i+1]
}

instance Head of R[1] {
    start: send Token[1] to R[2]
}
```

`instance Head of R[1]` replaces the whole body of `R[1]`. The specialization name is an alias of user's choice. `Head` and `R[1]` address the same actor in sends, receives, interaction lists and specifications. An index can have one specialization. Only the selected body is expanded, and the family index is available only in the family's own declaration. In the example above, `R[3]` sends to `R[1]`, whose replacement body sends to `R[2]`.

Indices are evaluated during expansion. Expressions support parentheses, unary `+` and `-`, and the binary integer operators `+`, `-`, `*`, `/` and `%`. Division truncates toward zero, and a zero divisor is an error. Index ranges in statements are available only in the common body of an actor family.

Both bounds must evaluate to nonnegative integers when declaring or addressing a non-cyclic family. The same rule applies to message ranges in receive alternatives, including empty ranges.

By default, an address outside the declared interval is an error. To enable wraparound, place `cyclic` after the upper bound, inside the brackets. In the common body, references to individual members of the same family then wrap at both ends. For example, in the ring above `R[i+1]` at `i = 3` denotes `R[1]`. References from another family, a specialization, a standalone actor or a specification are checked against the declared bounds.

### Indexed messages

`Token[2]` names a message token. Its identity is the base name and the integer index. Every occurrence denotes the same token in a send, receive or receive alternative, whichever actor sends or receives it. `Token`, `Token[1]` and `Token[2]` are three distinct tokens. In an actors family, `send Token[i+1] to R[i]` computes the message index and the receiver independently.

### `specs`
A dedicated block to define verification properties. Supports user-defined `ltl` and `ctl` formulas, as well as template properties (e.g., `FinishingProperty`).
```
specs {
    ltl Progress: "[] (Sender.start -> <> Receiver.done)";
    FinishingProperty;
}
```
For a detailed description of specifications see [specifications](../specifications/).

## Statements
### Labels
Labels name positions in an actor's execution for use in verification properties. Each label refers to the next statement in the same block after expansion. Within each actor, every label name must be unique across all blocks and branches. The name includes any indices added during expansion, so `seen[1]` and `seen[2]` are distinct labels. Different actors, including different members of a family, can reuse the same label name.
```
ready: start_label: send Msg to Receiver;
```
Both labels in this example refer to the same send. A label with no following statement in its block is an error.

`ACTOR_END` is reserved for actor termination. A property can refer to this position as `Actor.ACTOR_END`.

Some labels' names can be used to construct a template-based specifications, see [label-based.md](../specifications/label-based.md) document.

### `send`
Asynchronously sends a message (which acts as a simple token without payload) to the target actor's message queue. A send with a positive count is a macro that expands into that many consecutive `send` statements. Other actors can run between them. A count of zero expands to one `skip`.
```
send Msg to Receiver;
send 3 Msg to Receiver; // Sends 'Msg' 3 times sequentially
```

In the common body of an actor family, `send Msg to R[lo..hi]` visits each recipient in ascending order, including both endpoints. For example, `send 2 Echo to R[1..3]` expands to two sends to `R[1]`, then two to `R[2]`, then two to `R[3]`. With a count of zero, each recipient contributes one `skip`. Every recipient must exist. A label before the send refers to the first expanded statement.

If `lo > hi`, the send expands to exactly one `skip`, including when the count is zero. Any labels on the send refer to this `skip`, even at the end of a block.

### `receive`
Blocks the actor's execution until the specified message is at the head of the queue from the specified actor. A receive with a positive count is a macro that expands before IR generation into that many consecutive `receive` statements. Each receive waits independently for the next matching message. A count of zero expands to one `skip`. A label before the receive refers to the first expanded statement.
```
receive Msg from Sender;
receive 2 Msg from Sender; // Waits to receive 'Msg' twice sequentially
```

### `receive alts`
A branching construct that waits for one of several possible messages. The actor chooses one enabled branch whose message matches the head of its queue. If no messages match and the `otherwise` block is provided, it is executed instead. If `otherwise` is omitted, the actor blocks until one of the specified messages arrives.
```
receive alts {
    MsgA from Sender1 => {
        // Handle MsgA
    }
    MsgB from Sender2 => {
        // Handle MsgB
    }
    otherwise => {
        // Fallback action
    }
}
```

Consecutive headers ending in `=>` can share an instruction block. This macro is then expanded in source order, giving each concrete alternative its own copy of the block. If present, `otherwise` must be the final alternative and requires a separate block. In the example below, receiving either message sends one acknowledgement.

```
actor Receiver {
    waiting: receive alts {
        Ping from Sender =>
        Pong from Sender => { reply: send Ack to Sender }
        otherwise => { skip }
    }
}
```

`Receiver.waiting` names the receive itself. In a verification formula, `Receiver.reply[1]` names the send after `Ping` and `Receiver.reply[2]` the send after `Pong`. Header positions start at 1 within each group. A single-header group adds no position index.

In the common body of a family, a branch can bind an index on its message, its sender, or both. For a family declared as `actors [i in 1..4] R`, the following branch has four alternatives. For each value of `j`, it accepts `Vote[j]` from either of the two senders, then forwards that token to `R[i]`.

```
receive alts {
    Vote[j in 1..2] from R[k in 3..4] => {
        seen: send Vote[j] to R[i]
    }
}
```

An index bound on either the message or the sender can be used in both fields and in that branch's body. For example, `Vote[j] from R[j in 1..4]` accepts each token only from its correspondingly numbered sender. A nested branch can use the enclosing indices. Sibling branches may reuse an index name. Rebinding an index that is already in scope is an error.

Grouped headers bind their indices independently. Each copy of the shared block can use the indices of its own header and enclosing scopes. For example, if only the first header binds `j`, using `j` in the shared block is an error when the second header produces a copy.

Range is set directly on the message or sender. Both ranges in one header are independent. Their bounds can use the family index and any indices bound by enclosing branches. A reversed range has zero alternatives. Every enumerated sender must exist. At least one ordinary alternative must remain after expansion, error otherwise. A single trailing `otherwise` applies to the whole receive.

To name a label in a ranged branch, each enclosing branch is referenced through indexes, outermost first. Within one header, the message index precedes the sender index. The four alternatives of the single receive in `R[2]` each lead to a separate copy of the labeled send.

| Message received | Sender | Reference to the label |
|---|---|---|
| `Vote[1]` | `R[3]` | `R[2].seen[1][3]` |
| `Vote[1]` | `R[4]` | `R[2].seen[1][4]` |
| `Vote[2]` | `R[3]` | `R[2].seen[2][3]` |
| `Vote[2]` | `R[4]` | `R[2].seen[2][4]` |

All indices should be provided, even when a range has a single value. Each resulting label must identify one statement per actor.

For a grouped header, the header position comes before the message and sender indices. For example, `M from B => N[j in 5..6] from C => { seen: skip }` produces `seen[1]`, `seen[2][5]` and `seen[2][6]`. A header with an empty range keeps its position, so later headers keep their numbers. Nested groups and ranges append indices from the outermost header to the innermost. If two copies produce the same indexed label in one actor, an error is thrown.

### `choose`
Nondeterministically selects one of the provided execution branches.
```
choose {
    send Success to Node;
} or {
    send Failure to Node;
}
```

### `repeat`
With a nonnegative integer count, `repeat` executes the body that many times. Without a count, it repeats indefinitely until a `break`.
```
// Infinite loop
repeat {
    send Ping to Node;
}

// Countable loop
repeat 5 {
    send Ping to Node;
}
```

### `parallel`
The actor takes one step from any branch whose next instruction is enabled. A branch waiting to receive does not prevent a sibling from sending. If all unfinished branches are blocked, the actor waits until a step becomes available. The block completes when all branches finish or a branch executes a `break` that exits the block. Nested `parallel` blocks are forbidden.
```
parallel {
    send MsgA to Node1;
    receive AckA from Node1;
} and {
    send MsgB to Node2;
    receive AckB from Node2;
}
```

### `break`
Exits the current innermost `repeat` loop or `parallel` block.
```
repeat {
    receive alts {
        StopMsg from Controller => { break; }
        otherwise => { skip; }
    }
}
```

If `parallel` block is exited, all branches stop, and execution is transferred to the successor of the blocks.

### `skip`
A no-op instruction. It does nothing and simply passes control to the next instruction.
```
skip;
```
