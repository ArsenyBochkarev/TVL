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

inline visit(outgoing, in1, in2, in3) {
    outgoing!TOK;
    if
    :: in1?TOK
    :: in2?TOK
    :: in3?TOK
    fi
}

inline visit_both(to_x, to_y, in1, in2, in3) {
    if
    :: visit(to_x, in1, in2, in3); visit(to_y, in1, in2, in3)
    :: visit(to_y, in1, in2, in3); visit(to_x, in1, in2, in3)
    fi
}

inline return_to_parent(parent) {
    atomic { parent!TOK; finished[_pid] = true }
}

active proctype A() {
    if
    :: visit(ab, ba, ca, da); visit_both(ac, ad, ba, ca, da)
    :: visit(ac, ba, ca, da); visit_both(ab, ad, ba, ca, da)
    :: visit(ad, ba, ca, da); visit_both(ab, ac, ba, ca, da)
    fi;
decide: finished[_pid] = true
}

active proctype B() {
    chan parent;
    if
    :: ab?TOK -> parent = ba; bc!TOK
    :: cb?TOK -> parent = bc; ba!TOK
    fi;
    if
    :: ab?TOK
    :: cb?TOK
    fi;
    return_to_parent(parent)
}

active proctype C() {
    if
    :: ac?TOK -> visit_both(cb, cd, ac, bc, dc); return_to_parent(ca)
    :: bc?TOK -> visit_both(ca, cd, ac, bc, dc); return_to_parent(cb)
    :: dc?TOK ->
        if
        :: visit(ca, ac, bc, dc); visit(cb, ac, bc, dc);
        done: return_to_parent(cd)
        :: visit(cb, ac, bc, dc); visit(ca, ac, bc, dc);
            return_to_parent(cd)
        fi
    fi
}

active proctype D() {
    chan parent;
    if
    :: ad?TOK -> parent = da; dc!TOK
    :: cd?TOK -> parent = dc; da!TOK
    fi;
    if
    :: ad?TOK
    :: cd?TOK
    fi;
    return_to_parent(parent)
}

ltl FinishingProperty { <> (finished[0] && finished[1] && finished[2] && finished[3]) }
ltl Correctness { [] (finished[0] -> (finished[1] && finished[2] && finished[3])) }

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
