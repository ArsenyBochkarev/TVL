bool finished[4];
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

inline visit(outgoing, incoming) {
    outgoing!TOK;
    incoming?TOK
}

inline visit_both(to_x, from_x, to_y, from_y) {
    if
    :: visit(to_x, from_x);
        visit(to_y, from_y)
    :: visit(to_y, from_y);
        visit(to_x, from_x)
    fi
}

active proctype A() {
    if
    :: visit(ab, ba);
        visit_both(ac, ca, ad, da)
    :: visit(ac, ca);
        visit_both(ab, ba, ad, da)
    :: visit(ad, da);
        visit_both(ab, ba, ac, ca)
    fi;
decide: skip;
    finished[_pid] = true
}

active proctype B() {
    if
    :: ab?TOK ->
        visit(bc, cb);
        ba!TOK
    :: cb?TOK ->
        visit(ba, ab);
        bc!TOK
    fi;
    finished[_pid] = true
}

active proctype C() {
    if
    :: ac?TOK ->
        visit_both(cb, bc, cd, dc);
        ca!TOK
    :: bc?TOK ->
        visit_both(ca, ac, cd, dc);
        cb!TOK
    :: dc?TOK ->
        if
        :: visit(ca, ac);
            visit(cb, bc);
            cd!TOK;
            done: skip
        :: visit(cb, bc);
            visit(ca, ac);
            cd!TOK
        fi
    fi;
    finished[_pid] = true
}

active proctype D() {
    if
    :: ad?TOK ->
        visit(dc, cd);
        da!TOK
    :: cd?TOK ->
        visit(da, ad);
        dc!TOK
    fi;
    finished[_pid] = true
}

ltl Correctness { finished[0] -> (finished[1] && finished[2] && finished[3]) }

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
    [] ((finished[0] && finished[1] && finished[2] && finished[3]) ->
        (len(ab) == 0 && len(ba) == 0 &&
         len(ac) == 0 && len(ca) == 0 &&
         len(ad) == 0 && len(da) == 0 &&
         len(bc) == 0 && len(cb) == 0 &&
         len(cd) == 0 && len(dc) == 0))
}
