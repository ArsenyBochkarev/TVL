bool finished[3];
#define K 20
mtype = { TOK };
chan ab = [K] of { mtype };
chan ba = [K] of { mtype };
chan cb = [K] of { mtype };
chan bc = [K] of { mtype };

active proctype A() {
    ab!TOK;
    ba?TOK;
    finished[_pid] = true
}

active proctype B() {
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

active proctype C() {
    cb!TOK;
    bc?TOK;
    finished[_pid] = true
}

ltl FinishingProperty { <>(finished[0] && finished[1] && finished[2]) }

ltl MsgDeliveredProperty {
    [] (len(ab) > 0 -> <> (len(ab) == 0)) &&
    [] (len(ba) > 0 -> <> (len(ba) == 0)) &&
    [] (len(cb) > 0 -> <> (len(cb) == 0)) &&
    [] (len(bc) > 0 -> <> (len(bc) == 0))
}

ltl ValidityProperty {
    [] ((finished[0] && finished[1] && finished[2]) ->
        (len(ab) == 0 && len(ba) == 0 && len(cb) == 0 && len(bc) == 0))
}
