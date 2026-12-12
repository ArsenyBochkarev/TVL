bool finished[5];
#define K 20
mtype = { TOK };
chan ab = [K] of { mtype };
chan ba = [K] of { mtype };
chan ac = [K] of { mtype };
chan ca = [K] of { mtype };
chan ad = [K] of { mtype };
chan da = [K] of { mtype };
chan bc = [K] of { mtype };
chan cb = [K] of { mtype };
chan cd = [K] of { mtype };
chan dc = [K] of { mtype };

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
        run Node(true,  3, ab, ba, ac, ca, ad, da);
        run Node(false, 2, ba, ab, bc, cb, bc, cb);
        run Node(false, 3, ca, ac, cb, bc, cd, dc);
        run Node(false, 2, da, ad, dc, cd, dc, cd)
    }
}

ltl FinishingProperty { <> (finished[1] && finished[2] && finished[3] && finished[4]) }
ltl Correctness { [] (finished[1] -> (finished[2] && finished[3] && finished[4])) }

ltl MsgDeliveredProperty {
    [] (len(ab) > 0 -> <> (len(ab) == 0)) &&
    [] (len(ba) > 0 -> <> (len(ba) == 0)) &&
    [] (len(ac) > 0 -> <> (len(ac) == 0)) &&
    [] (len(ca) > 0 -> <> (len(ca) == 0)) &&
    [] (len(ad) > 0 -> <> (len(ad) == 0)) &&
    [] (len(da) > 0 -> <> (len(da) == 0)) &&
    [] (len(bc) > 0 -> <> (len(bc) == 0)) &&
    [] (len(cb) > 0 -> <> (len(cb) == 0)) &&
    [] (len(cd) > 0 -> <> (len(cd) == 0)) &&
    [] (len(dc) > 0 -> <> (len(dc) == 0))
}

ltl ValidityProperty {
    [] ((finished[1] && finished[2] && finished[3] && finished[4]) ->
        (len(ab) == 0 && len(ba) == 0 &&
         len(ac) == 0 && len(ca) == 0 &&
         len(ad) == 0 && len(da) == 0 &&
         len(bc) == 0 && len(cb) == 0 &&
         len(cd) == 0 && len(dc) == 0))
}
