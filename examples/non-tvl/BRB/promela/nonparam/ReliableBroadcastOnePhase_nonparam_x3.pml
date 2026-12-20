// 12 actors. Each directed link has its own bounded queue.
#define K 20
mtype = { INIT, ECHO };
chan q1_2 = [K] of { mtype };
chan q1_3 = [K] of { mtype };
chan q1_4 = [K] of { mtype };
chan q1_5 = [K] of { mtype };
chan q1_6 = [K] of { mtype };
chan q1_7 = [K] of { mtype };
chan q1_8 = [K] of { mtype };
chan q1_9 = [K] of { mtype };
chan q1_10 = [K] of { mtype };
chan q1_11 = [K] of { mtype };
chan q1_12 = [K] of { mtype };
chan q2_1 = [K] of { mtype };
chan q2_3 = [K] of { mtype };
chan q2_4 = [K] of { mtype };
chan q2_5 = [K] of { mtype };
chan q2_6 = [K] of { mtype };
chan q2_7 = [K] of { mtype };
chan q2_8 = [K] of { mtype };
chan q2_9 = [K] of { mtype };
chan q2_10 = [K] of { mtype };
chan q2_11 = [K] of { mtype };
chan q2_12 = [K] of { mtype };
chan q3_1 = [K] of { mtype };
chan q3_2 = [K] of { mtype };
chan q3_4 = [K] of { mtype };
chan q3_5 = [K] of { mtype };
chan q3_6 = [K] of { mtype };
chan q3_7 = [K] of { mtype };
chan q3_8 = [K] of { mtype };
chan q3_9 = [K] of { mtype };
chan q3_10 = [K] of { mtype };
chan q3_11 = [K] of { mtype };
chan q3_12 = [K] of { mtype };
chan q4_1 = [K] of { mtype };
chan q4_2 = [K] of { mtype };
chan q4_3 = [K] of { mtype };
chan q4_5 = [K] of { mtype };
chan q4_6 = [K] of { mtype };
chan q4_7 = [K] of { mtype };
chan q4_8 = [K] of { mtype };
chan q4_9 = [K] of { mtype };
chan q4_10 = [K] of { mtype };
chan q4_11 = [K] of { mtype };
chan q4_12 = [K] of { mtype };
chan q5_1 = [K] of { mtype };
chan q5_2 = [K] of { mtype };
chan q5_3 = [K] of { mtype };
chan q5_4 = [K] of { mtype };
chan q5_6 = [K] of { mtype };
chan q5_7 = [K] of { mtype };
chan q5_8 = [K] of { mtype };
chan q5_9 = [K] of { mtype };
chan q5_10 = [K] of { mtype };
chan q5_11 = [K] of { mtype };
chan q5_12 = [K] of { mtype };
chan q6_1 = [K] of { mtype };
chan q6_2 = [K] of { mtype };
chan q6_3 = [K] of { mtype };
chan q6_4 = [K] of { mtype };
chan q6_5 = [K] of { mtype };
chan q6_7 = [K] of { mtype };
chan q6_8 = [K] of { mtype };
chan q6_9 = [K] of { mtype };
chan q6_10 = [K] of { mtype };
chan q6_11 = [K] of { mtype };
chan q6_12 = [K] of { mtype };
chan q7_1 = [K] of { mtype };
chan q7_2 = [K] of { mtype };
chan q7_3 = [K] of { mtype };
chan q7_4 = [K] of { mtype };
chan q7_5 = [K] of { mtype };
chan q7_6 = [K] of { mtype };
chan q7_8 = [K] of { mtype };
chan q7_9 = [K] of { mtype };
chan q7_10 = [K] of { mtype };
chan q7_11 = [K] of { mtype };
chan q7_12 = [K] of { mtype };
chan q8_1 = [K] of { mtype };
chan q8_2 = [K] of { mtype };
chan q8_3 = [K] of { mtype };
chan q8_4 = [K] of { mtype };
chan q8_5 = [K] of { mtype };
chan q8_6 = [K] of { mtype };
chan q8_7 = [K] of { mtype };
chan q8_9 = [K] of { mtype };
chan q8_10 = [K] of { mtype };
chan q8_11 = [K] of { mtype };
chan q8_12 = [K] of { mtype };
chan q9_1 = [K] of { mtype };
chan q9_2 = [K] of { mtype };
chan q9_3 = [K] of { mtype };
chan q9_4 = [K] of { mtype };
chan q9_5 = [K] of { mtype };
chan q9_6 = [K] of { mtype };
chan q9_7 = [K] of { mtype };
chan q9_8 = [K] of { mtype };
chan q9_10 = [K] of { mtype };
chan q9_11 = [K] of { mtype };
chan q9_12 = [K] of { mtype };
chan q10_1 = [K] of { mtype };
chan q10_2 = [K] of { mtype };
chan q10_3 = [K] of { mtype };
chan q10_4 = [K] of { mtype };
chan q10_5 = [K] of { mtype };
chan q10_6 = [K] of { mtype };
chan q10_7 = [K] of { mtype };
chan q10_8 = [K] of { mtype };
chan q10_9 = [K] of { mtype };
chan q10_11 = [K] of { mtype };
chan q10_12 = [K] of { mtype };
chan q11_1 = [K] of { mtype };
chan q11_2 = [K] of { mtype };
chan q11_3 = [K] of { mtype };
chan q11_4 = [K] of { mtype };
chan q11_5 = [K] of { mtype };
chan q11_6 = [K] of { mtype };
chan q11_7 = [K] of { mtype };
chan q11_8 = [K] of { mtype };
chan q11_9 = [K] of { mtype };
chan q11_10 = [K] of { mtype };
chan q11_12 = [K] of { mtype };
chan q12_1 = [K] of { mtype };
chan q12_2 = [K] of { mtype };
chan q12_3 = [K] of { mtype };
chan q12_4 = [K] of { mtype };
chan q12_5 = [K] of { mtype };
chan q12_6 = [K] of { mtype };
chan q12_7 = [K] of { mtype };
chan q12_8 = [K] of { mtype };
chan q12_9 = [K] of { mtype };
chan q12_10 = [K] of { mtype };
chan q12_11 = [K] of { mtype };

/* Each actor records when it reaches its final control position */
bool done[12];
bool initiated, idle_start;

proctype Node1() {
    if
    :: initiated = true;
       q1_2!INIT;
       q1_3!INIT;
       q1_4!INIT;
       q1_5!INIT;
       q1_6!INIT;
       q1_7!INIT;
       q1_8!INIT;
       q1_9!INIT;
       q1_10!INIT;
       q1_11!INIT;
       q1_12!INIT;
       q1_2!ECHO;
       q1_3!ECHO;
       q1_4!ECHO;
       q1_5!ECHO;
       q1_6!ECHO;
       q1_7!ECHO;
       q1_8!ECHO;
       q1_9!ECHO;
       q1_10!ECHO;
       q1_11!ECHO;
       q1_12!ECHO;
       if
       :: q2_1?ECHO
       :: q3_1?ECHO
       :: q4_1?ECHO
       :: q5_1?ECHO
       :: q6_1?ECHO
       :: q7_1?ECHO
       :: q8_1?ECHO
       :: q9_1?ECHO
       :: q10_1?ECHO
       :: q11_1?ECHO
       :: q12_1?ECHO
       fi;
       if
       :: q2_1?ECHO
       :: q3_1?ECHO
       :: q4_1?ECHO
       :: q5_1?ECHO
       :: q6_1?ECHO
       :: q7_1?ECHO
       :: q8_1?ECHO
       :: q9_1?ECHO
       :: q10_1?ECHO
       :: q11_1?ECHO
       :: q12_1?ECHO
       fi;
    :: idle_start = true;
       if
       :: q2_1?ECHO
       :: q3_1?ECHO
       :: q4_1?ECHO
       :: q5_1?ECHO
       :: q6_1?ECHO
       :: q7_1?ECHO
       :: q8_1?ECHO
       :: q9_1?ECHO
       :: q10_1?ECHO
       :: q11_1?ECHO
       :: q12_1?ECHO
       fi;
       if
       :: q2_1?ECHO
       :: q3_1?ECHO
       :: q4_1?ECHO
       :: q5_1?ECHO
       :: q6_1?ECHO
       :: q7_1?ECHO
       :: q8_1?ECHO
       :: q9_1?ECHO
       :: q10_1?ECHO
       :: q11_1?ECHO
       :: q12_1?ECHO
       fi;
    fi;
    done[0] = true
}

proctype Node2() {
    if
    :: skip;
       q1_2?INIT;
       q2_1!ECHO;
       q2_3!ECHO;
       q2_4!ECHO;
       q2_5!ECHO;
       q2_6!ECHO;
       q2_7!ECHO;
       q2_8!ECHO;
       q2_9!ECHO;
       q2_10!ECHO;
       q2_11!ECHO;
       q2_12!ECHO;
       if
       :: q1_2?ECHO
       :: q3_2?ECHO
       :: q4_2?ECHO
       :: q5_2?ECHO
       :: q6_2?ECHO
       :: q7_2?ECHO
       :: q8_2?ECHO
       :: q9_2?ECHO
       :: q10_2?ECHO
       :: q11_2?ECHO
       :: q12_2?ECHO
       fi;
       if
       :: q1_2?ECHO
       :: q3_2?ECHO
       :: q4_2?ECHO
       :: q5_2?ECHO
       :: q6_2?ECHO
       :: q7_2?ECHO
       :: q8_2?ECHO
       :: q9_2?ECHO
       :: q10_2?ECHO
       :: q11_2?ECHO
       :: q12_2?ECHO
       fi;
    :: skip;
       if
       :: q1_2?ECHO
       :: q3_2?ECHO
       :: q4_2?ECHO
       :: q5_2?ECHO
       :: q6_2?ECHO
       :: q7_2?ECHO
       :: q8_2?ECHO
       :: q9_2?ECHO
       :: q10_2?ECHO
       :: q11_2?ECHO
       :: q12_2?ECHO
       :: q1_2?INIT
       fi;
       if
       :: q1_2?ECHO
       :: q3_2?ECHO
       :: q4_2?ECHO
       :: q5_2?ECHO
       :: q6_2?ECHO
       :: q7_2?ECHO
       :: q8_2?ECHO
       :: q9_2?ECHO
       :: q10_2?ECHO
       :: q11_2?ECHO
       :: q12_2?ECHO
       :: q1_2?INIT
       fi;
       q2_1!ECHO;
       q2_3!ECHO;
       q2_4!ECHO;
       q2_5!ECHO;
       q2_6!ECHO;
       q2_7!ECHO;
       q2_8!ECHO;
       q2_9!ECHO;
       q2_10!ECHO;
       q2_11!ECHO;
       q2_12!ECHO;
    fi;
    done[1] = true
}

proctype Node3() {
    if
    :: skip;
       q1_3?INIT;
       q3_1!ECHO;
       q3_2!ECHO;
       q3_4!ECHO;
       q3_5!ECHO;
       q3_6!ECHO;
       q3_7!ECHO;
       q3_8!ECHO;
       q3_9!ECHO;
       q3_10!ECHO;
       q3_11!ECHO;
       q3_12!ECHO;
       if
       :: q1_3?ECHO
       :: q2_3?ECHO
       :: q4_3?ECHO
       :: q5_3?ECHO
       :: q6_3?ECHO
       :: q7_3?ECHO
       :: q8_3?ECHO
       :: q9_3?ECHO
       :: q10_3?ECHO
       :: q11_3?ECHO
       :: q12_3?ECHO
       fi;
       if
       :: q1_3?ECHO
       :: q2_3?ECHO
       :: q4_3?ECHO
       :: q5_3?ECHO
       :: q6_3?ECHO
       :: q7_3?ECHO
       :: q8_3?ECHO
       :: q9_3?ECHO
       :: q10_3?ECHO
       :: q11_3?ECHO
       :: q12_3?ECHO
       fi;
    :: skip;
       if
       :: q1_3?ECHO
       :: q2_3?ECHO
       :: q4_3?ECHO
       :: q5_3?ECHO
       :: q6_3?ECHO
       :: q7_3?ECHO
       :: q8_3?ECHO
       :: q9_3?ECHO
       :: q10_3?ECHO
       :: q11_3?ECHO
       :: q12_3?ECHO
       :: q1_3?INIT
       fi;
       if
       :: q1_3?ECHO
       :: q2_3?ECHO
       :: q4_3?ECHO
       :: q5_3?ECHO
       :: q6_3?ECHO
       :: q7_3?ECHO
       :: q8_3?ECHO
       :: q9_3?ECHO
       :: q10_3?ECHO
       :: q11_3?ECHO
       :: q12_3?ECHO
       :: q1_3?INIT
       fi;
       q3_1!ECHO;
       q3_2!ECHO;
       q3_4!ECHO;
       q3_5!ECHO;
       q3_6!ECHO;
       q3_7!ECHO;
       q3_8!ECHO;
       q3_9!ECHO;
       q3_10!ECHO;
       q3_11!ECHO;
       q3_12!ECHO;
    fi;
    done[2] = true
}

proctype Node4() {
    if
    :: skip;
       q1_4?INIT;
       q4_1!ECHO;
       q4_2!ECHO;
       q4_3!ECHO;
       q4_5!ECHO;
       q4_6!ECHO;
       q4_7!ECHO;
       q4_8!ECHO;
       q4_9!ECHO;
       q4_10!ECHO;
       q4_11!ECHO;
       q4_12!ECHO;
       if
       :: q1_4?ECHO
       :: q2_4?ECHO
       :: q3_4?ECHO
       :: q5_4?ECHO
       :: q6_4?ECHO
       :: q7_4?ECHO
       :: q8_4?ECHO
       :: q9_4?ECHO
       :: q10_4?ECHO
       :: q11_4?ECHO
       :: q12_4?ECHO
       fi;
       if
       :: q1_4?ECHO
       :: q2_4?ECHO
       :: q3_4?ECHO
       :: q5_4?ECHO
       :: q6_4?ECHO
       :: q7_4?ECHO
       :: q8_4?ECHO
       :: q9_4?ECHO
       :: q10_4?ECHO
       :: q11_4?ECHO
       :: q12_4?ECHO
       fi;
    :: skip;
       if
       :: q1_4?ECHO
       :: q2_4?ECHO
       :: q3_4?ECHO
       :: q5_4?ECHO
       :: q6_4?ECHO
       :: q7_4?ECHO
       :: q8_4?ECHO
       :: q9_4?ECHO
       :: q10_4?ECHO
       :: q11_4?ECHO
       :: q12_4?ECHO
       :: q1_4?INIT
       fi;
       if
       :: q1_4?ECHO
       :: q2_4?ECHO
       :: q3_4?ECHO
       :: q5_4?ECHO
       :: q6_4?ECHO
       :: q7_4?ECHO
       :: q8_4?ECHO
       :: q9_4?ECHO
       :: q10_4?ECHO
       :: q11_4?ECHO
       :: q12_4?ECHO
       :: q1_4?INIT
       fi;
       q4_1!ECHO;
       q4_2!ECHO;
       q4_3!ECHO;
       q4_5!ECHO;
       q4_6!ECHO;
       q4_7!ECHO;
       q4_8!ECHO;
       q4_9!ECHO;
       q4_10!ECHO;
       q4_11!ECHO;
       q4_12!ECHO;
    fi;
    done[3] = true
}

proctype Node5() {
    if
    :: skip;
       q1_5?INIT;
       q5_1!ECHO;
       q5_2!ECHO;
       q5_3!ECHO;
       q5_4!ECHO;
       q5_6!ECHO;
       q5_7!ECHO;
       q5_8!ECHO;
       q5_9!ECHO;
       q5_10!ECHO;
       q5_11!ECHO;
       q5_12!ECHO;
       if
       :: q1_5?ECHO
       :: q2_5?ECHO
       :: q3_5?ECHO
       :: q4_5?ECHO
       :: q6_5?ECHO
       :: q7_5?ECHO
       :: q8_5?ECHO
       :: q9_5?ECHO
       :: q10_5?ECHO
       :: q11_5?ECHO
       :: q12_5?ECHO
       fi;
       if
       :: q1_5?ECHO
       :: q2_5?ECHO
       :: q3_5?ECHO
       :: q4_5?ECHO
       :: q6_5?ECHO
       :: q7_5?ECHO
       :: q8_5?ECHO
       :: q9_5?ECHO
       :: q10_5?ECHO
       :: q11_5?ECHO
       :: q12_5?ECHO
       fi;
    :: skip;
       if
       :: q1_5?ECHO
       :: q2_5?ECHO
       :: q3_5?ECHO
       :: q4_5?ECHO
       :: q6_5?ECHO
       :: q7_5?ECHO
       :: q8_5?ECHO
       :: q9_5?ECHO
       :: q10_5?ECHO
       :: q11_5?ECHO
       :: q12_5?ECHO
       :: q1_5?INIT
       fi;
       if
       :: q1_5?ECHO
       :: q2_5?ECHO
       :: q3_5?ECHO
       :: q4_5?ECHO
       :: q6_5?ECHO
       :: q7_5?ECHO
       :: q8_5?ECHO
       :: q9_5?ECHO
       :: q10_5?ECHO
       :: q11_5?ECHO
       :: q12_5?ECHO
       :: q1_5?INIT
       fi;
       q5_1!ECHO;
       q5_2!ECHO;
       q5_3!ECHO;
       q5_4!ECHO;
       q5_6!ECHO;
       q5_7!ECHO;
       q5_8!ECHO;
       q5_9!ECHO;
       q5_10!ECHO;
       q5_11!ECHO;
       q5_12!ECHO;
    fi;
    done[4] = true
}

proctype Node6() {
    if
    :: skip;
       q1_6?INIT;
       q6_1!ECHO;
       q6_2!ECHO;
       q6_3!ECHO;
       q6_4!ECHO;
       q6_5!ECHO;
       q6_7!ECHO;
       q6_8!ECHO;
       q6_9!ECHO;
       q6_10!ECHO;
       q6_11!ECHO;
       q6_12!ECHO;
       if
       :: q1_6?ECHO
       :: q2_6?ECHO
       :: q3_6?ECHO
       :: q4_6?ECHO
       :: q5_6?ECHO
       :: q7_6?ECHO
       :: q8_6?ECHO
       :: q9_6?ECHO
       :: q10_6?ECHO
       :: q11_6?ECHO
       :: q12_6?ECHO
       fi;
       if
       :: q1_6?ECHO
       :: q2_6?ECHO
       :: q3_6?ECHO
       :: q4_6?ECHO
       :: q5_6?ECHO
       :: q7_6?ECHO
       :: q8_6?ECHO
       :: q9_6?ECHO
       :: q10_6?ECHO
       :: q11_6?ECHO
       :: q12_6?ECHO
       fi;
    :: skip;
       if
       :: q1_6?ECHO
       :: q2_6?ECHO
       :: q3_6?ECHO
       :: q4_6?ECHO
       :: q5_6?ECHO
       :: q7_6?ECHO
       :: q8_6?ECHO
       :: q9_6?ECHO
       :: q10_6?ECHO
       :: q11_6?ECHO
       :: q12_6?ECHO
       :: q1_6?INIT
       fi;
       if
       :: q1_6?ECHO
       :: q2_6?ECHO
       :: q3_6?ECHO
       :: q4_6?ECHO
       :: q5_6?ECHO
       :: q7_6?ECHO
       :: q8_6?ECHO
       :: q9_6?ECHO
       :: q10_6?ECHO
       :: q11_6?ECHO
       :: q12_6?ECHO
       :: q1_6?INIT
       fi;
       q6_1!ECHO;
       q6_2!ECHO;
       q6_3!ECHO;
       q6_4!ECHO;
       q6_5!ECHO;
       q6_7!ECHO;
       q6_8!ECHO;
       q6_9!ECHO;
       q6_10!ECHO;
       q6_11!ECHO;
       q6_12!ECHO;
    fi;
    done[5] = true
}

proctype Node7() {
    if
    :: skip;
       q1_7?INIT;
       q7_1!ECHO;
       q7_2!ECHO;
       q7_3!ECHO;
       q7_4!ECHO;
       q7_5!ECHO;
       q7_6!ECHO;
       q7_8!ECHO;
       q7_9!ECHO;
       q7_10!ECHO;
       q7_11!ECHO;
       q7_12!ECHO;
       if
       :: q1_7?ECHO
       :: q2_7?ECHO
       :: q3_7?ECHO
       :: q4_7?ECHO
       :: q5_7?ECHO
       :: q6_7?ECHO
       :: q8_7?ECHO
       :: q9_7?ECHO
       :: q10_7?ECHO
       :: q11_7?ECHO
       :: q12_7?ECHO
       fi;
       if
       :: q1_7?ECHO
       :: q2_7?ECHO
       :: q3_7?ECHO
       :: q4_7?ECHO
       :: q5_7?ECHO
       :: q6_7?ECHO
       :: q8_7?ECHO
       :: q9_7?ECHO
       :: q10_7?ECHO
       :: q11_7?ECHO
       :: q12_7?ECHO
       fi;
    :: skip;
       if
       :: q1_7?ECHO
       :: q2_7?ECHO
       :: q3_7?ECHO
       :: q4_7?ECHO
       :: q5_7?ECHO
       :: q6_7?ECHO
       :: q8_7?ECHO
       :: q9_7?ECHO
       :: q10_7?ECHO
       :: q11_7?ECHO
       :: q12_7?ECHO
       :: q1_7?INIT
       fi;
       if
       :: q1_7?ECHO
       :: q2_7?ECHO
       :: q3_7?ECHO
       :: q4_7?ECHO
       :: q5_7?ECHO
       :: q6_7?ECHO
       :: q8_7?ECHO
       :: q9_7?ECHO
       :: q10_7?ECHO
       :: q11_7?ECHO
       :: q12_7?ECHO
       :: q1_7?INIT
       fi;
       q7_1!ECHO;
       q7_2!ECHO;
       q7_3!ECHO;
       q7_4!ECHO;
       q7_5!ECHO;
       q7_6!ECHO;
       q7_8!ECHO;
       q7_9!ECHO;
       q7_10!ECHO;
       q7_11!ECHO;
       q7_12!ECHO;
    fi;
    done[6] = true
}

proctype Node8() {
    if
    :: skip;
       q1_8?INIT;
       q8_1!ECHO;
       q8_2!ECHO;
       q8_3!ECHO;
       q8_4!ECHO;
       q8_5!ECHO;
       q8_6!ECHO;
       q8_7!ECHO;
       q8_9!ECHO;
       q8_10!ECHO;
       q8_11!ECHO;
       q8_12!ECHO;
       if
       :: q1_8?ECHO
       :: q2_8?ECHO
       :: q3_8?ECHO
       :: q4_8?ECHO
       :: q5_8?ECHO
       :: q6_8?ECHO
       :: q7_8?ECHO
       :: q9_8?ECHO
       :: q10_8?ECHO
       :: q11_8?ECHO
       :: q12_8?ECHO
       fi;
       if
       :: q1_8?ECHO
       :: q2_8?ECHO
       :: q3_8?ECHO
       :: q4_8?ECHO
       :: q5_8?ECHO
       :: q6_8?ECHO
       :: q7_8?ECHO
       :: q9_8?ECHO
       :: q10_8?ECHO
       :: q11_8?ECHO
       :: q12_8?ECHO
       fi;
    :: skip;
       if
       :: q1_8?ECHO
       :: q2_8?ECHO
       :: q3_8?ECHO
       :: q4_8?ECHO
       :: q5_8?ECHO
       :: q6_8?ECHO
       :: q7_8?ECHO
       :: q9_8?ECHO
       :: q10_8?ECHO
       :: q11_8?ECHO
       :: q12_8?ECHO
       :: q1_8?INIT
       fi;
       if
       :: q1_8?ECHO
       :: q2_8?ECHO
       :: q3_8?ECHO
       :: q4_8?ECHO
       :: q5_8?ECHO
       :: q6_8?ECHO
       :: q7_8?ECHO
       :: q9_8?ECHO
       :: q10_8?ECHO
       :: q11_8?ECHO
       :: q12_8?ECHO
       :: q1_8?INIT
       fi;
       q8_1!ECHO;
       q8_2!ECHO;
       q8_3!ECHO;
       q8_4!ECHO;
       q8_5!ECHO;
       q8_6!ECHO;
       q8_7!ECHO;
       q8_9!ECHO;
       q8_10!ECHO;
       q8_11!ECHO;
       q8_12!ECHO;
    fi;
    done[7] = true
}

proctype Node9() {
    if
    :: skip;
       q1_9?INIT;
       q9_1!ECHO;
       q9_2!ECHO;
       q9_3!ECHO;
       q9_4!ECHO;
       q9_5!ECHO;
       q9_6!ECHO;
       q9_7!ECHO;
       q9_8!ECHO;
       q9_10!ECHO;
       q9_11!ECHO;
       q9_12!ECHO;
       if
       :: q1_9?ECHO
       :: q2_9?ECHO
       :: q3_9?ECHO
       :: q4_9?ECHO
       :: q5_9?ECHO
       :: q6_9?ECHO
       :: q7_9?ECHO
       :: q8_9?ECHO
       :: q10_9?ECHO
       :: q11_9?ECHO
       :: q12_9?ECHO
       fi;
       if
       :: q1_9?ECHO
       :: q2_9?ECHO
       :: q3_9?ECHO
       :: q4_9?ECHO
       :: q5_9?ECHO
       :: q6_9?ECHO
       :: q7_9?ECHO
       :: q8_9?ECHO
       :: q10_9?ECHO
       :: q11_9?ECHO
       :: q12_9?ECHO
       fi;
    :: skip;
       if
       :: q1_9?ECHO
       :: q2_9?ECHO
       :: q3_9?ECHO
       :: q4_9?ECHO
       :: q5_9?ECHO
       :: q6_9?ECHO
       :: q7_9?ECHO
       :: q8_9?ECHO
       :: q10_9?ECHO
       :: q11_9?ECHO
       :: q12_9?ECHO
       :: q1_9?INIT
       fi;
       if
       :: q1_9?ECHO
       :: q2_9?ECHO
       :: q3_9?ECHO
       :: q4_9?ECHO
       :: q5_9?ECHO
       :: q6_9?ECHO
       :: q7_9?ECHO
       :: q8_9?ECHO
       :: q10_9?ECHO
       :: q11_9?ECHO
       :: q12_9?ECHO
       :: q1_9?INIT
       fi;
       q9_1!ECHO;
       q9_2!ECHO;
       q9_3!ECHO;
       q9_4!ECHO;
       q9_5!ECHO;
       q9_6!ECHO;
       q9_7!ECHO;
       q9_8!ECHO;
       q9_10!ECHO;
       q9_11!ECHO;
       q9_12!ECHO;
    fi;
    done[8] = true
}

proctype Node10() {
    if
    :: skip;
       q1_10?INIT;
       q10_1!ECHO;
       q10_2!ECHO;
       q10_3!ECHO;
       q10_4!ECHO;
       q10_5!ECHO;
       q10_6!ECHO;
       q10_7!ECHO;
       q10_8!ECHO;
       q10_9!ECHO;
       q10_11!ECHO;
       q10_12!ECHO;
       if
       :: q1_10?ECHO
       :: q2_10?ECHO
       :: q3_10?ECHO
       :: q4_10?ECHO
       :: q5_10?ECHO
       :: q6_10?ECHO
       :: q7_10?ECHO
       :: q8_10?ECHO
       :: q9_10?ECHO
       :: q11_10?ECHO
       :: q12_10?ECHO
       fi;
       if
       :: q1_10?ECHO
       :: q2_10?ECHO
       :: q3_10?ECHO
       :: q4_10?ECHO
       :: q5_10?ECHO
       :: q6_10?ECHO
       :: q7_10?ECHO
       :: q8_10?ECHO
       :: q9_10?ECHO
       :: q11_10?ECHO
       :: q12_10?ECHO
       fi;
    :: skip;
       if
       :: q1_10?ECHO
       :: q2_10?ECHO
       :: q3_10?ECHO
       :: q4_10?ECHO
       :: q5_10?ECHO
       :: q6_10?ECHO
       :: q7_10?ECHO
       :: q8_10?ECHO
       :: q9_10?ECHO
       :: q11_10?ECHO
       :: q12_10?ECHO
       :: q1_10?INIT
       fi;
       if
       :: q1_10?ECHO
       :: q2_10?ECHO
       :: q3_10?ECHO
       :: q4_10?ECHO
       :: q5_10?ECHO
       :: q6_10?ECHO
       :: q7_10?ECHO
       :: q8_10?ECHO
       :: q9_10?ECHO
       :: q11_10?ECHO
       :: q12_10?ECHO
       :: q1_10?INIT
       fi;
       q10_1!ECHO;
       q10_2!ECHO;
       q10_3!ECHO;
       q10_4!ECHO;
       q10_5!ECHO;
       q10_6!ECHO;
       q10_7!ECHO;
       q10_8!ECHO;
       q10_9!ECHO;
       q10_11!ECHO;
       q10_12!ECHO;
    fi;
    done[9] = true
}

proctype Node11() {
    if
    :: skip;
       q1_11?INIT;
       q11_1!ECHO;
       q11_2!ECHO;
       q11_3!ECHO;
       q11_4!ECHO;
       q11_5!ECHO;
       q11_6!ECHO;
       q11_7!ECHO;
       q11_8!ECHO;
       q11_9!ECHO;
       q11_10!ECHO;
       q11_12!ECHO;
       if
       :: q1_11?ECHO
       :: q2_11?ECHO
       :: q3_11?ECHO
       :: q4_11?ECHO
       :: q5_11?ECHO
       :: q6_11?ECHO
       :: q7_11?ECHO
       :: q8_11?ECHO
       :: q9_11?ECHO
       :: q10_11?ECHO
       :: q12_11?ECHO
       fi;
       if
       :: q1_11?ECHO
       :: q2_11?ECHO
       :: q3_11?ECHO
       :: q4_11?ECHO
       :: q5_11?ECHO
       :: q6_11?ECHO
       :: q7_11?ECHO
       :: q8_11?ECHO
       :: q9_11?ECHO
       :: q10_11?ECHO
       :: q12_11?ECHO
       fi;
    :: skip;
       if
       :: q1_11?ECHO
       :: q2_11?ECHO
       :: q3_11?ECHO
       :: q4_11?ECHO
       :: q5_11?ECHO
       :: q6_11?ECHO
       :: q7_11?ECHO
       :: q8_11?ECHO
       :: q9_11?ECHO
       :: q10_11?ECHO
       :: q12_11?ECHO
       :: q1_11?INIT
       fi;
       if
       :: q1_11?ECHO
       :: q2_11?ECHO
       :: q3_11?ECHO
       :: q4_11?ECHO
       :: q5_11?ECHO
       :: q6_11?ECHO
       :: q7_11?ECHO
       :: q8_11?ECHO
       :: q9_11?ECHO
       :: q10_11?ECHO
       :: q12_11?ECHO
       :: q1_11?INIT
       fi;
       q11_1!ECHO;
       q11_2!ECHO;
       q11_3!ECHO;
       q11_4!ECHO;
       q11_5!ECHO;
       q11_6!ECHO;
       q11_7!ECHO;
       q11_8!ECHO;
       q11_9!ECHO;
       q11_10!ECHO;
       q11_12!ECHO;
    fi;
    done[10] = true
}

proctype Node12() {
    if
    :: skip;
       q1_12?INIT;
       q12_1!ECHO;
       q12_2!ECHO;
       q12_3!ECHO;
       q12_4!ECHO;
       q12_5!ECHO;
       q12_6!ECHO;
       q12_7!ECHO;
       q12_8!ECHO;
       q12_9!ECHO;
       q12_10!ECHO;
       q12_11!ECHO;
       if
       :: q1_12?ECHO
       :: q2_12?ECHO
       :: q3_12?ECHO
       :: q4_12?ECHO
       :: q5_12?ECHO
       :: q6_12?ECHO
       :: q7_12?ECHO
       :: q8_12?ECHO
       :: q9_12?ECHO
       :: q10_12?ECHO
       :: q11_12?ECHO
       fi;
       if
       :: q1_12?ECHO
       :: q2_12?ECHO
       :: q3_12?ECHO
       :: q4_12?ECHO
       :: q5_12?ECHO
       :: q6_12?ECHO
       :: q7_12?ECHO
       :: q8_12?ECHO
       :: q9_12?ECHO
       :: q10_12?ECHO
       :: q11_12?ECHO
       fi;
    :: skip;
       if
       :: q1_12?ECHO
       :: q2_12?ECHO
       :: q3_12?ECHO
       :: q4_12?ECHO
       :: q5_12?ECHO
       :: q6_12?ECHO
       :: q7_12?ECHO
       :: q8_12?ECHO
       :: q9_12?ECHO
       :: q10_12?ECHO
       :: q11_12?ECHO
       :: q1_12?INIT
       fi;
       if
       :: q1_12?ECHO
       :: q2_12?ECHO
       :: q3_12?ECHO
       :: q4_12?ECHO
       :: q5_12?ECHO
       :: q6_12?ECHO
       :: q7_12?ECHO
       :: q8_12?ECHO
       :: q9_12?ECHO
       :: q10_12?ECHO
       :: q11_12?ECHO
       :: q1_12?INIT
       fi;
       q12_1!ECHO;
       q12_2!ECHO;
       q12_3!ECHO;
       q12_4!ECHO;
       q12_5!ECHO;
       q12_6!ECHO;
       q12_7!ECHO;
       q12_8!ECHO;
       q12_9!ECHO;
       q12_10!ECHO;
       q12_11!ECHO;
    fi;
    done[11] = true
}

init {
    atomic {
        run Node1();
        run Node2();
        run Node3();
        run Node4();
        run Node5();
        run Node6();
        run Node7();
        run Node8();
        run Node9();
        run Node10();
        run Node11();
        run Node12();
    }
}

#define any_done (done[0] || done[1] || done[2] || done[3] || done[4] || done[5] || done[6] || done[7] || done[8] || done[9] || done[10] || done[11])
#define all_done (done[0] && done[1] && done[2] && done[3] && done[4] && done[5] && done[6] && done[7] && done[8] && done[9] && done[10] && done[11])

ltl Relay { [] (any_done -> <> all_done) }
ltl Correctness { [] (initiated -> <> all_done) }
ltl Unforgeability { [] (idle_start -> [] !any_done) }
