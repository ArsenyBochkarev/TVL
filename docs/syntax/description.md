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

`actors` declares an indexed actor family. For example, `actors [i in 1..3] R` declares three independent actors, `R[1]`, `R[2]` and `R[3]`. Each has its own program counter and queues. TVL substitutes the value of `i` into the body of each member before generating IR.

```
module Ring

actors [i in 1..3 cyclic] R {
    send Token[i] to R[i+1]
}

instance Head of R[1] {
    start: send Token[1] to R[2]
}
```

`instance Head of R[1]` replaces the whole body of `R[1]`. The specialization name is an alias of the user's choice. `Head` and `R[1]` address the same actor in sends, receives, interaction lists and specifications. An index can have one specialization. Only the selected body is expanded. The actor family declaration binds `i` in its interaction list and common body. In the example above, `R[3]` sends to `R[1]`, whose replacement body sends to `R[2]`.

Indices are evaluated during expansion. Expressions support parentheses, unary `+` and `-`, and the binary integer operators `+`, `-`, `*`, `/` and `%`. Division truncates toward zero, and a zero divisor is an error.

The bodies of `actor`, `actors` and `instance` all support destination ranges in [`send`](#send), message and sender ranges in [`receive alts`](#receive-alts) and [choice ranges](#choice-ranges). Only the common actor family body inherits the index from the actor family declaration. All kinds of actors can use local indices bound by `receive alts` and `choose`.

Both bounds of every range must evaluate to nonnegative integers, even in cyclic actor families. For example, `2..1` is an empty range in a statement, while `0..-1` is an error.

By default, an address outside the declared interval is an error. To enable wraparound, place `cyclic` after the upper bound, inside the brackets. In the common body, references to individual members of the same actor family then wrap at both ends. For example, in the ring above `R[i+1]` at `i = 3` denotes `R[1]`. References from another actor family, a specialization, a standalone actor or a specification are checked against the declared bounds. An external reference to `R[-1]` in this example is an error because the declared indices are `1..3`. Nonempty actor ranges must fit within the declared bounds even for a cyclic actor family.

### Messages

A message is a named token with no payload. Its name can be used directly in a statement without a declaration. For example, when actor `Client` executes `send Token to Server`, it appends one `Token` to the queue from `Client` to `Server`. At `Server`, `receive Token from Client` consumes one message when `Token` is at the head of that queue. Sending the same message twice creates two queue entries.

#### Indexed messages

An optional index is part of the message name. `Token`, `Token[0]` and `Token[1]` are three distinct tokens. The index expression is evaluated during expansion and must produce a nonnegative integer. At `i = 2` in actor family `S`, `send Token[i+1] to R[i]` sends `Token[3]` to `R[2]`. The receiver can match it with `receive Token[3] from S[2]`. Message indices are independent of actor family bounds. A negative message index such as `Token[-1]` is an error even in a cyclic actor family.

A `receive alts` header can bind a message index. For example, `Token[j in 0..2] from Client => { send Ack[j] to Client }` creates three alternatives. Receiving `Token[2]` selects the copy that sends `Ack[2]`.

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
Labels name positions in an actor's execution for use in verification properties. Each label refers to the next statement in the same block after expansion. Within each actor, every label name must be unique across all blocks and branches. The name includes any indices added during expansion, so `seen[1]` and `seen[2]` are distinct labels. Different actors, including members of the same actor family, can reuse the same label name.
```
ready: start_label: send Token to Receiver;
```
Both labels in this example refer to the same send. A label with no following statement in its block is an error.

`ACTOR_END` is reserved for actor termination. `Actor.ACTOR_END` becomes true in the step that completes the actor's last command and stays true. For an actor with an empty body it is true from the initial state.

Some labels' names can be used to construct a template-based specifications, see [label-based.md](../specifications/label-based.md) document.

### `send`
Asynchronously sends a message to the target actor's queue. A send with a positive count is a macro that expands into that many consecutive `send` statements. Other actors can run between them. A count of zero expands to one `skip`. Each primitive send must address a different actor.
```
send Token to Receiver;
send 3 Token to Receiver; // Sends 'Token' 3 times sequentially
```

`send Token to R[lo..hi]` visits each recipient in ascending order, including both endpoints. For example, `send 2 Token to R[1..3]` expands to two sends to `R[1]`, then two to `R[2]`, then two to `R[3]`. Every recipient must exist. If a positive-count range includes the sending actor, the translator rejects the whole statement. With a count of zero, each recipient contributes one `skip`, including the sender. A label before the send refers to the first expanded statement.

The message index and both bounds can use indices in scope. For example, in actor family `S`, `send Token[2*i] to R[i..i+1]` at `i = 2` sends `Token[4]` to `R[2]` and then to `R[3]`. To send to every other member of `actors [i in 1..4] R`, use `send Token to R[1..i-1]` followed by `send Token to R[i+1..4]`.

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
        TokenPing from Sender =>
        TokenPong from Sender => { reply: send Token to Sender }
        otherwise => { skip }
    }
}
```

`Receiver.waiting` names the receive itself. In a verification formula, `Receiver.reply[1]` names the send after `TokenPing` and `Receiver.reply[2]` the send after `TokenPong`.

A branch can bind an index on its message, its sender, or both. In this example, `Sender` sends `INIT` to `N[2]`, `N[3]` and `N[4]` in sequence. It then performs one receive with three alternatives and acknowledges the sender of the selected `ECHO`.

```tvl
instance Sender of N[1] {
    snt: send INIT to N[2..4]
    receive alts {
        ECHO from N[j in 2..4] => { reply: send Ack to N[j] }
    }
}
```

`Sender.snt` names the first send to `N[2]`. The local index `j` is available in the branch body. In a formula, `Sender.reply[1]` names the acknowledgement to `N[2]`.

For `actors [i in 1..4] R`, the following branch has four alternatives. For each value of `j`, it accepts `Token[j]` from either of the two senders, then forwards that token to `Collector[i]` in a separate actor family.

```
receive alts {
    Token[j in 1..2] from R[k in 3..4] => {
        seen: send Token[j] to Collector[i]
    }
}
```

An index bound on either the message or the sender can be used in both fields and in that branch's body. For example, `Token[j] from R[j in 1..4]` accepts each token only from its correspondingly numbered sender. A nested branch can use the enclosing indices. Sibling branches may reuse an index name. Rebinding an index that is already in scope is an error.

Grouped headers bind their indices independently. Each copy of the shared block can use the indices of its own header and enclosing scopes. For example, if only the first header binds `j`, using `j` in the shared block is an error when the second header produces a copy.

Both ranges in one header are independent. Their bounds can use any index already in scope. A reversed range has zero alternatives. Every enumerated sender must exist. At least one ordinary alternative must remain after expansion. A single trailing `otherwise` applies to the whole receive.

After expansion, message branches are numbered from 1 across the entire `receive alts`. Headers are expanded in source order. Within a ranged header, message indices are enumerated in ascending order and, for each message, sender indices are enumerated in ascending order. An empty range contributes no branches and consumes no numbers.

A label gains a suffix `[branch number]` only when its block is copied by a range or by several headers sharing a body. This applies even to a range with one value. A single ordinary header with its own block counts toward the numbering. Labels in that block and in `otherwise` keep their enclosing path. In the example above, the four branches in `R[2]` lead to four copies of the labeled send.

| Message received | Sender | Reference to the label |
|---|---|---|
| `Token[1]` | `R[3]` | `R[2].seen[1]` |
| `Token[1]` | `R[4]` | `R[2].seen[2]` |
| `Token[2]` | `R[3]` | `R[2].seen[3]` |
| `Token[2]` | `R[4]` | `R[2].seen[4]` |

A nested `receive alts` starts its own numbering for each outer branch. Consider the following fragment in the common body of the non-cyclic actor family `actors [i in 2..2] R`. The outer header expands into two alternatives, one for `Start[5]` and one for `Start[6]`, in that order. Receiving `Start[6]` from `P` reaches `R[2].wait[2]`. Within that copy, `Stop` from `P` reaches `R[2].seen[2][1]`, and `Ack[7]` from `S[4]` reaches `R[2].seen[2][3]`.

```tvl
receive alts {
    Start[j in 5..6] from P => {
        wait: receive alts {
            Stop from P =>
            Ack[k in 7..8] from S[m in 3..4] => { seen: skip }
        }
    }
}
```

### `choose`
The actor nondeterministically selects one branch in a single step. Other actors may run before the first statement of the selected branch executes.
```
choose {
    send TokenSuccess to Node;
} or {
    send TokenFailure to Node;
}
```

#### Choice ranges

A range after `choose` or any `or` is a macro that applies only to the following block. Before IR generation the translator expands all groups into a single ordinary Core-TVL `choose`. Each `[i in lo..hi]` group contributes one branch per integer from `lo` to `hi` inclusive, in ascending order. The index exists only during expansion.

```tvl
select: choose [i in 1..2] {
    sent: send Request to N[i]
    receive Ack from N[i]
} or [i in 5..6] {
    sent: send Notify to N[i]
} or {
    cancel: send Cancel to Coordinator
}
```

This is one choice with five branches. The first two send a request to `N[1]` or `N[2]` and wait for an acknowledgement from the same actor. The next two notify `N[5]` or `N[6]`. The last branch cancels the operation. Branch order gives no priority, and overlapping ranges contribute their branches independently.

As in [`receive alts`](#receive-alts), branch positions start at 1 and run across the entire expanded `choose`. Each label in a ranged block gains the suffix `[branch position]`, even for a range with a single value. Ordinary branches count toward the numbering and keep their enclosing label path. Empty ranges consume no positions.

If the example runs in actor `A`, the four sends to `N` have labels `A.sent[1]` through `A.sent[4]`. For example, `A.sent[3]` identifies the notification to `N[5]`. The choice itself is `A.select`, and the fifth branch sends at `A.cancel`. Nested choices and receives start their own numbering in each copy. A reference such as `A.sent[2][1]` uses the outer position first.

The bounds use indices already in scope. Each copy binds `i` only within its block, including in the bounds of nested ranges. Sibling groups can reuse the same name. Rebinding an enclosing index is an error. References such as `N[i]` follow the usual addressing rules of the enclosing actor. A nested `choose` remains a separate choice at its original position.

A range with `lo > hi` contributes no branches. Equal bounds contribute one. At least two branches must remain after expansion. A single group such as `choose [i in 1..3] { receive TOK from N[i] }` is sufficient. The choice does not check the queues. Even if only `N[2]` has sent `TOK`, the actor can choose `N[1]` and block waiting for it.

The translator allows up to 100,000 branches generated by choice ranges per module, including copies in nested choices and actor families. Exceeding this limit stops translation at the offending range. Ordinary branches do not count toward the limit.

### `repeat`
The count in `repeat` is an integer expression evaluated during expansion. Its value must be between 0 and 2147483647 inclusive. For example, in `actors [i in 0..3] R { repeat i { send Token[i] to Sink } }`, the four actors send 0, 1, 2 and 3 messages respectively. Without a count, `repeat` runs until a `break`.
```
// Infinite loop
repeat {
    send Token to Node;
}

// Countable loop
repeat 5 {
    send Token to Node;
}
```

### `parallel`
The actor takes one step from any branch whose next instruction is enabled. A branch waiting to receive does not prevent a sibling from sending. If all unfinished branches are blocked, the actor waits until a step becomes available. The block completes when all branches finish or a branch executes a `break` that exits the block. Nested `parallel` blocks are forbidden.
```
parallel {
    send TokenA to Node1;
    receive AckA from Node1;
} and {
    send TokenB to Node2;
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
