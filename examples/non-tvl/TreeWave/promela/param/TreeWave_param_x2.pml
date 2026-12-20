bool finished[7];
#define K 20
mtype = { TOK };
chan q1_2 = [K] of { mtype };
chan q2_1 = [K] of { mtype };
chan q2_3 = [K] of { mtype };
chan q3_2 = [K] of { mtype };
chan q3_4 = [K] of { mtype };
chan q4_3 = [K] of { mtype };
chan q4_5 = [K] of { mtype };
chan q5_4 = [K] of { mtype };
chan q5_6 = [K] of { mtype };
chan q6_5 = [K] of { mtype };

proctype Leaf(chan up, reply) {
    up!TOK;
    reply?TOK;
    finished[_pid] = true
}

proctype Relay(chan collect, up, reply, down) {
    collect?TOK;
    up!TOK;
    reply?TOK;
    down!TOK;
    finished[_pid] = true
}

proctype Controller() {
    if
    :: q2_3?TOK ->
        q4_3?TOK;
        q3_2!TOK;
        q3_4!TOK
    :: q4_3?TOK ->
        q2_3?TOK;
        q3_4!TOK;
        q3_2!TOK
    fi;
    finished[_pid] = true
}

init {
    atomic {
        run Leaf(q1_2, q2_1);
        run Relay(q1_2, q2_3, q3_2, q2_1);
        run Controller();
        run Relay(q5_4, q4_3, q3_4, q4_5);
        run Relay(q6_5, q5_4, q4_5, q5_6);
        run Leaf(q6_5, q5_6)
    }
}

ltl FinishingProperty { <>(finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6]) }

ltl MsgDeliveredProperty { <>[] (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0) }

ltl ValidityProperty { [] ((finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6]) -> (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0)) }
