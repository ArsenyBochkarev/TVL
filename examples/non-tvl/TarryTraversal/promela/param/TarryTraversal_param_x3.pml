bool finished[13];
#define K 20
mtype = { TOK };
chan ab1 = [K] of { mtype };
chan ac = [K] of { mtype };
chan ad1 = [K] of { mtype };
chan b1a = [K] of { mtype };
chan b1b2 = [K] of { mtype };
chan b2b1 = [K] of { mtype };
chan b2b3 = [K] of { mtype };
chan b3b2 = [K] of { mtype };
chan b3b4 = [K] of { mtype };
chan b4b3 = [K] of { mtype };
chan b4b5 = [K] of { mtype };
chan b5b4 = [K] of { mtype };
chan b5c = [K] of { mtype };
chan ca = [K] of { mtype };
chan cb5 = [K] of { mtype };
chan cd5 = [K] of { mtype };
chan d5d4 = [K] of { mtype };
chan d5c = [K] of { mtype };
chan d4d3 = [K] of { mtype };
chan d4d5 = [K] of { mtype };
chan d3d2 = [K] of { mtype };
chan d3d4 = [K] of { mtype };
chan d2d1 = [K] of { mtype };
chan d2d3 = [K] of { mtype };
chan d1a = [K] of { mtype };
chan d1d2 = [K] of { mtype };

proctype Node(bool initiator; byte degree;
              chan out0, in0, out1, in1, out2, in2) {
    bit used[3];
    chan outgoing[3];
    byte parent, next;

    d_step {
        outgoing[0] = out0;
        outgoing[1] = out1;
        outgoing[2] = out2
    }
    if
    :: initiator -> skip
    :: !initiator ->
        if
        :: in0?TOK -> parent = 0
        :: in1?TOK -> parent = 1
        :: degree == 3 && in2?[TOK] -> in2?TOK; parent = 2
        fi;
        used[parent] = true
    fi;
    do
    :: !used[0] || !used[1] || (degree == 3 && !used[2]) ->
        if
        :: !used[0] -> next = 0
        :: !used[1] -> next = 1
        :: degree == 3 && !used[2] -> next = 2
        fi;
        used[next] = true;
        outgoing[next]!TOK;
        if
        :: in0?TOK
        :: in1?TOK
        :: degree == 3 && in2?[TOK] -> in2?TOK
        fi
    :: else -> break
    od;
    if
    :: initiator -> decide: finished[_pid] = true
    :: !initiator -> atomic { outgoing[parent]!TOK; finished[_pid] = true }
    fi
}

init {
    atomic {
        run Node(true, 3, ab1, b1a, ac, ca, ad1, d1a);
        run Node(false, 2, b1a, ab1, b1b2, b2b1, b1b2, b2b1);
        run Node(false, 2, b2b1, b1b2, b2b3, b3b2, b2b3, b3b2);
        run Node(false, 2, b3b2, b2b3, b3b4, b4b3, b3b4, b4b3);
        run Node(false, 2, b4b3, b3b4, b4b5, b5b4, b4b5, b5b4);
        run Node(false, 2, b5b4, b4b5, b5c, cb5, b5c, cb5);
        run Node(false, 3, ca, ac, cb5, b5c, cd5, d5c);
        run Node(false, 2, d5d4, d4d5, d5c, cd5, d5c, cd5);
        run Node(false, 2, d4d3, d3d4, d4d5, d5d4, d4d5, d5d4);
        run Node(false, 2, d3d2, d2d3, d3d4, d4d3, d3d4, d4d3);
        run Node(false, 2, d2d1, d1d2, d2d3, d3d2, d2d3, d3d2);
        run Node(false, 2, d1a, ad1, d1d2, d2d1, d1d2, d2d1)
    }
}

ltl FinishingProperty { <> (finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9] && finished[10] && finished[11] && finished[12]) }
ltl Correctness { [] (finished[1] -> (finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9] && finished[10] && finished[11] && finished[12])) }

// Each directed edge carries at most one token. All queues eventually stay empty.
ltl MsgDeliveredProperty {
    [] <> (len(ab1) == 0 &&
           len(ac) == 0 &&
           len(ad1) == 0 &&
           len(b1a) == 0 &&
           len(b1b2) == 0 &&
           len(b2b1) == 0 &&
           len(b2b3) == 0 &&
           len(b3b2) == 0 &&
           len(b3b4) == 0 &&
           len(b4b3) == 0 &&
           len(b4b5) == 0 &&
           len(b5b4) == 0 &&
           len(b5c) == 0 &&
           len(ca) == 0 &&
           len(cb5) == 0 &&
           len(cd5) == 0 &&
           len(d5d4) == 0 &&
           len(d5c) == 0 &&
           len(d4d3) == 0 &&
           len(d4d5) == 0 &&
           len(d3d2) == 0 &&
           len(d3d4) == 0 &&
           len(d2d1) == 0 &&
           len(d2d3) == 0 &&
           len(d1a) == 0 &&
           len(d1d2) == 0)
}

ltl ValidityProperty {
    [] ((finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9] && finished[10] && finished[11] && finished[12]) ->
        (len(ab1) == 0 &&
         len(ac) == 0 &&
         len(ad1) == 0 &&
         len(b1a) == 0 &&
         len(b1b2) == 0 &&
         len(b2b1) == 0 &&
         len(b2b3) == 0 &&
         len(b3b2) == 0 &&
         len(b3b4) == 0 &&
         len(b4b3) == 0 &&
         len(b4b5) == 0 &&
         len(b5b4) == 0 &&
         len(b5c) == 0 &&
         len(ca) == 0 &&
         len(cb5) == 0 &&
         len(cd5) == 0 &&
         len(d5d4) == 0 &&
         len(d5c) == 0 &&
         len(d4d3) == 0 &&
         len(d4d5) == 0 &&
         len(d3d2) == 0 &&
         len(d3d4) == 0 &&
         len(d2d1) == 0 &&
         len(d2d3) == 0 &&
         len(d1a) == 0 &&
         len(d1d2) == 0))
}
