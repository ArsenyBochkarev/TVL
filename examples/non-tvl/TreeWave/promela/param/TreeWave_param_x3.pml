bool finished[10];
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
chan q6_7 = [K] of { mtype };
chan q7_6 = [K] of { mtype };
chan q7_8 = [K] of { mtype };
chan q8_7 = [K] of { mtype };
chan q8_9 = [K] of { mtype };
chan q9_8 = [K] of { mtype };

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
    :: q4_5?TOK ->
        q6_5?TOK;
        q5_4!TOK;
        q5_6!TOK
    :: q6_5?TOK ->
        q4_5?TOK;
        q5_6!TOK;
        q5_4!TOK
    fi;
    finished[_pid] = true
}

init {
    atomic {
        run Leaf(q1_2, q2_1);
        run Relay(q1_2, q2_3, q3_2, q2_1);
        run Relay(q2_3, q3_4, q4_3, q3_2);
        run Relay(q3_4, q4_5, q5_4, q4_3);
        run Controller();
        run Relay(q7_6, q6_5, q5_6, q6_7);
        run Relay(q8_7, q7_6, q6_7, q7_8);
        run Relay(q9_8, q8_7, q7_8, q8_9);
        run Leaf(q9_8, q8_9)
    }
}

ltl FinishingProperty { <>(finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9]) }

ltl MsgDeliveredProperty { <>[] (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0 && len(q6_7) == 0 && len(q7_6) == 0 && len(q7_8) == 0 && len(q8_7) == 0 && len(q8_9) == 0 && len(q9_8) == 0) }

ltl ValidityProperty { [] ((finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8] && finished[9]) -> (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0 && len(q6_7) == 0 && len(q7_6) == 0 && len(q7_8) == 0 && len(q8_7) == 0 && len(q8_9) == 0 && len(q9_8) == 0)) }
