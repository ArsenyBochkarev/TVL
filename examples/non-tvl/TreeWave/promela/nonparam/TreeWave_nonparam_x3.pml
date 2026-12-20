bool finished[9];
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

active proctype V1() {
    q1_2!TOK;
    q2_1?TOK;
    finished[_pid] = true
}

active proctype V2() {
    q1_2?TOK;
    q2_3!TOK;
    q3_2?TOK;
    q2_1!TOK;
    finished[_pid] = true
}

active proctype V3() {
    q2_3?TOK;
    q3_4!TOK;
    q4_3?TOK;
    q3_2!TOK;
    finished[_pid] = true
}

active proctype V4() {
    q3_4?TOK;
    q4_5!TOK;
    q5_4?TOK;
    q4_3!TOK;
    finished[_pid] = true
}

active proctype V6() {
    q7_6?TOK;
    q6_5!TOK;
    q5_6?TOK;
    q6_7!TOK;
    finished[_pid] = true
}

active proctype V7() {
    q8_7?TOK;
    q7_6!TOK;
    q6_7?TOK;
    q7_8!TOK;
    finished[_pid] = true
}

active proctype V8() {
    q9_8?TOK;
    q8_7!TOK;
    q7_8?TOK;
    q8_9!TOK;
    finished[_pid] = true
}

active proctype V9() {
    q9_8!TOK;
    q8_9?TOK;
    finished[_pid] = true
}

active proctype Controller() {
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

ltl FinishingProperty { <>(finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8]) }

ltl MsgDeliveredProperty { <>[] (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0 && len(q6_7) == 0 && len(q7_6) == 0 && len(q7_8) == 0 && len(q8_7) == 0 && len(q8_9) == 0 && len(q9_8) == 0) }

ltl ValidityProperty { [] ((finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5] && finished[6] && finished[7] && finished[8]) -> (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0 && len(q6_7) == 0 && len(q7_6) == 0 && len(q7_8) == 0 && len(q8_7) == 0 && len(q8_9) == 0 && len(q9_8) == 0)) }
