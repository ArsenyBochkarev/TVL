### TVL label-based specifications

List a template in `specs` to generate an LTL property for each matching pair of labels.

```tvl
module Recovery
actor A {
    fail_crash: skip
    start_recovery: send Ping to Supervisor
}
actor Supervisor {}
specs { RecoveryProperty; }
```

A template cannot determine which copies to pair. For example, requiring every failure to reach every recovery point could link mutually exclusive branches of a choice.

All four name patterns are forbidden inside `expand`, ranged `choose` and `or` branches, and `receive alts` bodies shared by multiple headers or copied by a message or sender range. The [label rules](../syntax/description.md#labels) apply to nested blocks, empty ranges and single-value ranges, even when the template is absent from `specs`. An actor index such as the one in `A[2].start_echo` is allowed.

To check recovery within each copy, rename the labels and use the new names with explicit copy indices in the formula.

```tvl
module Recovery
actor A {
    expand [i in 1..2] {
        fault: skip
        resumed: skip
    }
}
specs {
    ltl Paired: "G (A.fault[1] -> F A.resumed[1]) && G (A.fault[2] -> F A.resumed[2])";
}
```

##### Recovery property
Labels names: **`fail_*`** and **`start_*`**. Exact name to use in `specs` block: **`RecoveryProperty`**.

After a failure, the same actor must eventually reach each recovery point. The translator pairs every `fail_*` label with every `start_*` label in that actor. Both prefixes are case-insensitive and the suffixes can differ.

Temporal formula: `G (A.fail_crash -> F A.start_recovery)`.

##### Loss detection property
Labels names: **`expired_msg_*`** and **`*_loss_detected`**. Exact name to use in `specs` block: **`LossDetectionProperty`**.

When a message expires in one actor, each other actor with a matching detection label must eventually reach it. The message name must match exactly, as in `Broker.expired_msg_Ping` and `Client.Ping_loss_detected`. Both label patterns are case-sensitive.

Temporal formula: `G (Broker.expired_msg_Ping -> F Client.Ping_loss_detected)`.
