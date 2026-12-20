bool finished[6];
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

active proctype V4() {
    q5_4?TOK;
    q4_3!TOK;
    q3_4?TOK;
    q4_5!TOK;
    finished[_pid] = true
}

active proctype V5() {
    q6_5?TOK;
    q5_4!TOK;
    q4_5?TOK;
    q5_6!TOK;
    finished[_pid] = true
}

active proctype V6() {
    q6_5!TOK;
    q5_6?TOK;
    finished[_pid] = true
}

active proctype Controller() {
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

ltl FinishingProperty { <>(finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5]) }

ltl MsgDeliveredProperty { <>[] (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0) }

ltl ValidityProperty { [] ((finished[0] && finished[1] && finished[2] && finished[3] && finished[4] && finished[5]) -> (len(q1_2) == 0 && len(q2_1) == 0 && len(q2_3) == 0 && len(q3_2) == 0 && len(q3_4) == 0 && len(q4_3) == 0 && len(q4_5) == 0 && len(q5_4) == 0 && len(q5_6) == 0 && len(q6_5) == 0)) }
