bool finished[12];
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
    :: b2b3?TOK -> parent = b3b2; b3b4!TOK
    :: b4b3?TOK -> parent = b3b4; b3b2!TOK
    fi;
    if
    :: b2b3?TOK
    :: b4b3?TOK
    fi;
    return_to_parent(parent)
}

active proctype B4() {
    chan parent;
    if
    :: b3b4?TOK -> parent = b4b3; b4b5!TOK
    :: b5b4?TOK -> parent = b4b5; b4b3!TOK
    fi;
    if
    :: b3b4?TOK
    :: b5b4?TOK
    fi;
    return_to_parent(parent)
}

active proctype B5() {
    chan parent;
    if
    :: b4b5?TOK -> parent = b5b4; b5c!TOK
    :: cb5?TOK -> parent = b5c; b5b4!TOK
    fi;
    if
    :: b4b5?TOK
    :: cb5?TOK
    fi;
    return_to_parent(parent)
}

active proctype C() {
    if
    :: ac?TOK -> visit_both(cb5, cd5, ac, b5c, d5c); return_to_parent(ca)
    :: b5c?TOK -> visit_both(ca, cd5, ac, b5c, d5c); return_to_parent(cb5)
    :: d5c?TOK ->
        if
        :: visit(ca, ac, b5c, d5c); visit(cb5, ac, b5c, d5c);
        done: return_to_parent(cd5)
        :: visit(cb5, ac, b5c, d5c); visit(ca, ac, b5c, d5c);
            return_to_parent(cd5)
        fi
    fi
}

active proctype D5() {
    chan parent;
    if
    :: d4d5?TOK -> parent = d5d4; d5c!TOK
    :: cd5?TOK -> parent = d5c; d5d4!TOK
    fi;
    if
    :: d4d5?TOK
    :: cd5?TOK
    fi;
    return_to_parent(parent)
}

active proctype D4() {
    chan parent;
    if
    :: d3d4?TOK -> parent = d4d3; d4d5!TOK
    :: d5d4?TOK -> parent = d4d5; d4d3!TOK
    fi;
    if
    :: d3d4?TOK
    :: d5d4?TOK
    fi;
    return_to_parent(parent)
}

active proctype D3() {
    chan parent;
    if
    :: d2d3?TOK -> parent = d3d2; d3d4!TOK
    :: d4d3?TOK -> parent = d3d4; d3d2!TOK
    fi;
    if
    :: d2d3?TOK
    :: d4d3?TOK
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

ltl FinishingProperty { <> (finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9] && finished[10] && finished[11]) }
ltl Correctness { [] (finished[0] -> (finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9] && finished[10] && finished[11])) }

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
    [] ((finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9] && finished[10] && finished[11]) ->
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
