### TVL user-defined specifications
TVL allows users to define their own specifications based on labels set in actors. It is possible to use both LTL and CTL for this purpose, but only if target model checker supports it.
E.g.
```
...
specs {
    ltl R2EndsR3: "[] (R2.R2Receive -> <> (R3.R3Break))";
}
```

Here, `R2Receive` and `R3Break` are labels set on actors R2 and R3, respectively. This specification may be read as "Whenever actor `R2` passes through the `R2Receive` label, actor `R3` will subsequently pass through the `R3Break` label".

##### Single actor finishing property
Use `N1.ACTOR_END` in a specification to refer to the position where actor `N1` has finished executing.
```
...
specs {
    ltl Agreement: "G (N1.ACTOR_END -> F (N2.ACTOR_END && N3.ACTOR_END && N4.ACTOR_END))";
}
```

Notice the fact that there are no labels `ACTOR_END` in the code. The `N1.ACTOR_END` exists only in the `Agreement` specification.

##### Labels on actors families

LTL and CTL formulas address individual actors families members by a concrete integer index. For a specialization declared as `instance Head of A[1]`, `Head.ready` and `A[1].ready` refer to the same position in the replacement body. `A[2].ACTOR_END` refers to termination of the second member.

```
module Votes
actors [i in 1..3] A {
    receive alts {
        Vote[j in 1..2] from A[1] => { seen: skip }
    }
}
instance Head of A[1] {
    ready: send Vote[1] to A[2]
}
specs {
    ltl Delivery: "[] (Head.ready -> <> A[2].seen[1])";
    ctl CanFinish: "EF A[2].ACTOR_END";
}
```

In this example, `A[2].seen[1]` and `A[2].seen[2]` denote distinct positions. A reference such as `A[2].seen` is missing the branch index. Supply one index for each enclosing branch binding, from outermost to innermost and in message-before-sender order within each header. A label outside ranged branches uses its ordinary name, for example `Head.ready`.
