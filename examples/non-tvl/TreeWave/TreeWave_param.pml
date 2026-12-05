bool finished[4];
#define K 20
mtype = { TOK };
chan ab = [K] of { mtype };
chan ba = [K] of { mtype };
chan cb = [K] of { mtype };
chan bc = [K] of { mtype };

proctype Leaf(chan to_parent, from_parent) {
    to_parent!TOK;
    from_parent?TOK;
    finished[_pid] = true
}

proctype Controller() {
    if
    :: ab?TOK ->
        cb?TOK;
        ba!TOK;
        bc!TOK
    :: cb?TOK ->
        ab?TOK;
        bc!TOK;
        ba!TOK
    fi;
    finished[_pid] = true
}

init {
    atomic {
        run Leaf(ab, ba);
        run Controller();
        run Leaf(cb, bc)
    }
}

ltl FinishingProperty { <>(finished[1] && finished[2] && finished[3]) }

ltl MsgDeliveredProperty {
    [] (len(ab) > 0 -> <> (len(ab) == 0)) &&
    [] (len(ba) > 0 -> <> (len(ba) == 0)) &&
    [] (len(cb) > 0 -> <> (len(cb) == 0)) &&
    [] (len(bc) > 0 -> <> (len(bc) == 0))
}

ltl ValidityProperty {
    [] ((finished[1] && finished[2] && finished[3]) ->
        (len(ab) == 0 && len(ba) == 0 && len(cb) == 0 && len(bc) == 0))
}
