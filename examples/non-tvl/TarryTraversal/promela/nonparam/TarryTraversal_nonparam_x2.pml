bool finished[8];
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
chan b3c = [K] of { mtype };
chan ca = [K] of { mtype };
chan cb3 = [K] of { mtype };
chan cd3 = [K] of { mtype };
chan d3d2 = [K] of { mtype };
chan d3c = [K] of { mtype };
chan d2d1 = [K] of { mtype };
chan d2d3 = [K] of { mtype };
chan d1a = [K] of { mtype };
chan d1d2 = [K] of { mtype };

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
    :: visit(ab1, b1a, ca, d1a); visit_both(ac, ad1, b1a, ca, d1a)
    :: visit(ac, b1a, ca, d1a); visit_both(ab1, ad1, b1a, ca, d1a)
    :: visit(ad1, b1a, ca, d1a); visit_both(ab1, ac, b1a, ca, d1a)
    fi;
decide: finished[_pid] = true
}

active proctype B1() {
    chan parent;
    if
    :: ab1?TOK -> parent = b1a; b1b2!TOK
    :: b2b1?TOK -> parent = b1b2; b1a!TOK
    fi;
    if
    :: ab1?TOK
    :: b2b1?TOK
    fi;
    return_to_parent(parent)
}

active proctype B2() {
    chan parent;
    if
    :: b1b2?TOK -> parent = b2b1; b2b3!TOK
    :: b3b2?TOK -> parent = b2b3; b2b1!TOK
    fi;
    if
    :: b1b2?TOK
    :: b3b2?TOK
    fi;
    return_to_parent(parent)
}

active proctype B3() {
    chan parent;
    if
    :: b2b3?TOK -> parent = b3b2; b3c!TOK
    :: cb3?TOK -> parent = b3c; b3b2!TOK
    fi;
    if
    :: b2b3?TOK
    :: cb3?TOK
    fi;
    return_to_parent(parent)
}

active proctype C() {
    if
    :: ac?TOK -> visit_both(cb3, cd3, ac, b3c, d3c); return_to_parent(ca)
    :: b3c?TOK -> visit_both(ca, cd3, ac, b3c, d3c); return_to_parent(cb3)
    :: d3c?TOK ->
        if
        :: visit(ca, ac, b3c, d3c); visit(cb3, ac, b3c, d3c);
        done: return_to_parent(cd3)
        :: visit(cb3, ac, b3c, d3c); visit(ca, ac, b3c, d3c);
            return_to_parent(cd3)
        fi
    fi
}

active proctype D3() {
    chan parent;
    if
    :: d2d3?TOK -> parent = d3d2; d3c!TOK
    :: cd3?TOK -> parent = d3c; d3d2!TOK
    fi;
    if
    :: d2d3?TOK
    :: cd3?TOK
    fi;
    return_to_parent(parent)
}

active proctype D2() {
    chan parent;
    if
    :: d1d2?TOK -> parent = d2d1; d2d3!TOK
    :: d3d2?TOK -> parent = d2d3; d2d1!TOK
    fi;
    if
    :: d1d2?TOK
    :: d3d2?TOK
    fi;
    return_to_parent(parent)
}

active proctype D1() {
    chan parent;
    if
    :: ad1?TOK -> parent = d1a; d1d2!TOK
    :: d2d1?TOK -> parent = d1d2; d1a!TOK
    fi;
    if
    :: ad1?TOK
    :: d2d1?TOK
    fi;
    return_to_parent(parent)
}

ltl FinishingProperty { <> (finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7]) }
ltl Correctness { [] (finished[0] -> (finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7])) }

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
           len(b3c) == 0 &&
           len(ca) == 0 &&
           len(cb3) == 0 &&
           len(cd3) == 0 &&
           len(d3d2) == 0 &&
           len(d3c) == 0 &&
           len(d2d1) == 0 &&
           len(d2d3) == 0 &&
           len(d1a) == 0 &&
           len(d1d2) == 0)
}

ltl ValidityProperty {
    [] ((finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7]) ->
        (len(ab1) == 0 &&
         len(ac) == 0 &&
         len(ad1) == 0 &&
         len(b1a) == 0 &&
         len(b1b2) == 0 &&
         len(b2b1) == 0 &&
         len(b2b3) == 0 &&
         len(b3b2) == 0 &&
         len(b3c) == 0 &&
         len(ca) == 0 &&
         len(cb3) == 0 &&
         len(cd3) == 0 &&
         len(d3d2) == 0 &&
         len(d3c) == 0 &&
         len(d2d1) == 0 &&
         len(d2d3) == 0 &&
         len(d1a) == 0 &&
         len(d1d2) == 0))
}
