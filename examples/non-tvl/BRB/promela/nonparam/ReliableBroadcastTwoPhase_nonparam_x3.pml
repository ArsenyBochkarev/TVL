// 12 actors. Each directed link has its own bounded queue.
#define K 20
#define THRESHOLD 10
mtype = { INIT, ECHO, VOTE };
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

proctype Node1() {
    byte received;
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
    if
    :: skip;
       for (received : 1 .. THRESHOLD) {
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
       };
       q1_2!VOTE;
       q1_3!VOTE;
       q1_4!VOTE;
       q1_5!VOTE;
       q1_6!VOTE;
       q1_7!VOTE;
       q1_8!VOTE;
       q1_9!VOTE;
       q1_10!VOTE;
       q1_11!VOTE;
       q1_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q2_1?VOTE
           :: q3_1?VOTE
           :: q4_1?VOTE
           :: q5_1?VOTE
           :: q6_1?VOTE
           :: q7_1?VOTE
           :: q8_1?VOTE
           :: q9_1?VOTE
           :: q10_1?VOTE
           :: q11_1?VOTE
           :: q12_1?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD - 1) {
           if
           :: q2_1?VOTE
           :: q3_1?VOTE
           :: q4_1?VOTE
           :: q5_1?VOTE
           :: q6_1?VOTE
           :: q7_1?VOTE
           :: q8_1?VOTE
           :: q9_1?VOTE
           :: q10_1?VOTE
           :: q11_1?VOTE
           :: q12_1?VOTE
           fi;
       };
       do
       :: if
          :: q2_1?VOTE
          :: q3_1?VOTE
          :: q4_1?VOTE
          :: q5_1?VOTE
          :: q6_1?VOTE
          :: q7_1?VOTE
          :: q8_1?VOTE
          :: q9_1?VOTE
          :: q10_1?VOTE
          :: q11_1?VOTE
          :: q12_1?VOTE
          fi;
          q1_2!VOTE;
          q1_3!VOTE;
          q1_4!VOTE;
          q1_5!VOTE;
          q1_6!VOTE;
          q1_7!VOTE;
          q1_8!VOTE;
          q1_9!VOTE;
          q1_10!VOTE;
          q1_11!VOTE;
          q1_12!VOTE;
       od;
    fi;
    done[0] = true
}

proctype Node2() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q2_1!VOTE;
       q2_3!VOTE;
       q2_4!VOTE;
       q2_5!VOTE;
       q2_6!VOTE;
       q2_7!VOTE;
       q2_8!VOTE;
       q2_9!VOTE;
       q2_10!VOTE;
       q2_11!VOTE;
       q2_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_2?VOTE
           :: q3_2?VOTE
           :: q4_2?VOTE
           :: q5_2?VOTE
           :: q6_2?VOTE
           :: q7_2?VOTE
           :: q8_2?VOTE
           :: q9_2?VOTE
           :: q10_2?VOTE
           :: q11_2?VOTE
           :: q12_2?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_2?VOTE
           :: q3_2?VOTE
           :: q4_2?VOTE
           :: q5_2?VOTE
           :: q6_2?VOTE
           :: q7_2?VOTE
           :: q8_2?VOTE
           :: q9_2?VOTE
           :: q10_2?VOTE
           :: q11_2?VOTE
           :: q12_2?VOTE
           fi;
       };
       q2_1!VOTE;
       q2_3!VOTE;
       q2_4!VOTE;
       q2_5!VOTE;
       q2_6!VOTE;
       q2_7!VOTE;
       q2_8!VOTE;
       q2_9!VOTE;
       q2_10!VOTE;
       q2_11!VOTE;
       q2_12!VOTE;
    fi;
    done[1] = true
}

proctype Node3() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q3_1!VOTE;
       q3_2!VOTE;
       q3_4!VOTE;
       q3_5!VOTE;
       q3_6!VOTE;
       q3_7!VOTE;
       q3_8!VOTE;
       q3_9!VOTE;
       q3_10!VOTE;
       q3_11!VOTE;
       q3_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_3?VOTE
           :: q2_3?VOTE
           :: q4_3?VOTE
           :: q5_3?VOTE
           :: q6_3?VOTE
           :: q7_3?VOTE
           :: q8_3?VOTE
           :: q9_3?VOTE
           :: q10_3?VOTE
           :: q11_3?VOTE
           :: q12_3?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_3?VOTE
           :: q2_3?VOTE
           :: q4_3?VOTE
           :: q5_3?VOTE
           :: q6_3?VOTE
           :: q7_3?VOTE
           :: q8_3?VOTE
           :: q9_3?VOTE
           :: q10_3?VOTE
           :: q11_3?VOTE
           :: q12_3?VOTE
           fi;
       };
       q3_1!VOTE;
       q3_2!VOTE;
       q3_4!VOTE;
       q3_5!VOTE;
       q3_6!VOTE;
       q3_7!VOTE;
       q3_8!VOTE;
       q3_9!VOTE;
       q3_10!VOTE;
       q3_11!VOTE;
       q3_12!VOTE;
    fi;
    done[2] = true
}

proctype Node4() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q4_1!VOTE;
       q4_2!VOTE;
       q4_3!VOTE;
       q4_5!VOTE;
       q4_6!VOTE;
       q4_7!VOTE;
       q4_8!VOTE;
       q4_9!VOTE;
       q4_10!VOTE;
       q4_11!VOTE;
       q4_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_4?VOTE
           :: q2_4?VOTE
           :: q3_4?VOTE
           :: q5_4?VOTE
           :: q6_4?VOTE
           :: q7_4?VOTE
           :: q8_4?VOTE
           :: q9_4?VOTE
           :: q10_4?VOTE
           :: q11_4?VOTE
           :: q12_4?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_4?VOTE
           :: q2_4?VOTE
           :: q3_4?VOTE
           :: q5_4?VOTE
           :: q6_4?VOTE
           :: q7_4?VOTE
           :: q8_4?VOTE
           :: q9_4?VOTE
           :: q10_4?VOTE
           :: q11_4?VOTE
           :: q12_4?VOTE
           fi;
       };
       q4_1!VOTE;
       q4_2!VOTE;
       q4_3!VOTE;
       q4_5!VOTE;
       q4_6!VOTE;
       q4_7!VOTE;
       q4_8!VOTE;
       q4_9!VOTE;
       q4_10!VOTE;
       q4_11!VOTE;
       q4_12!VOTE;
    fi;
    done[3] = true
}

proctype Node5() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q5_1!VOTE;
       q5_2!VOTE;
       q5_3!VOTE;
       q5_4!VOTE;
       q5_6!VOTE;
       q5_7!VOTE;
       q5_8!VOTE;
       q5_9!VOTE;
       q5_10!VOTE;
       q5_11!VOTE;
       q5_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_5?VOTE
           :: q2_5?VOTE
           :: q3_5?VOTE
           :: q4_5?VOTE
           :: q6_5?VOTE
           :: q7_5?VOTE
           :: q8_5?VOTE
           :: q9_5?VOTE
           :: q10_5?VOTE
           :: q11_5?VOTE
           :: q12_5?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_5?VOTE
           :: q2_5?VOTE
           :: q3_5?VOTE
           :: q4_5?VOTE
           :: q6_5?VOTE
           :: q7_5?VOTE
           :: q8_5?VOTE
           :: q9_5?VOTE
           :: q10_5?VOTE
           :: q11_5?VOTE
           :: q12_5?VOTE
           fi;
       };
       q5_1!VOTE;
       q5_2!VOTE;
       q5_3!VOTE;
       q5_4!VOTE;
       q5_6!VOTE;
       q5_7!VOTE;
       q5_8!VOTE;
       q5_9!VOTE;
       q5_10!VOTE;
       q5_11!VOTE;
       q5_12!VOTE;
    fi;
    done[4] = true
}

proctype Node6() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q6_1!VOTE;
       q6_2!VOTE;
       q6_3!VOTE;
       q6_4!VOTE;
       q6_5!VOTE;
       q6_7!VOTE;
       q6_8!VOTE;
       q6_9!VOTE;
       q6_10!VOTE;
       q6_11!VOTE;
       q6_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_6?VOTE
           :: q2_6?VOTE
           :: q3_6?VOTE
           :: q4_6?VOTE
           :: q5_6?VOTE
           :: q7_6?VOTE
           :: q8_6?VOTE
           :: q9_6?VOTE
           :: q10_6?VOTE
           :: q11_6?VOTE
           :: q12_6?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_6?VOTE
           :: q2_6?VOTE
           :: q3_6?VOTE
           :: q4_6?VOTE
           :: q5_6?VOTE
           :: q7_6?VOTE
           :: q8_6?VOTE
           :: q9_6?VOTE
           :: q10_6?VOTE
           :: q11_6?VOTE
           :: q12_6?VOTE
           fi;
       };
       q6_1!VOTE;
       q6_2!VOTE;
       q6_3!VOTE;
       q6_4!VOTE;
       q6_5!VOTE;
       q6_7!VOTE;
       q6_8!VOTE;
       q6_9!VOTE;
       q6_10!VOTE;
       q6_11!VOTE;
       q6_12!VOTE;
    fi;
    done[5] = true
}

proctype Node7() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q7_1!VOTE;
       q7_2!VOTE;
       q7_3!VOTE;
       q7_4!VOTE;
       q7_5!VOTE;
       q7_6!VOTE;
       q7_8!VOTE;
       q7_9!VOTE;
       q7_10!VOTE;
       q7_11!VOTE;
       q7_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_7?VOTE
           :: q2_7?VOTE
           :: q3_7?VOTE
           :: q4_7?VOTE
           :: q5_7?VOTE
           :: q6_7?VOTE
           :: q8_7?VOTE
           :: q9_7?VOTE
           :: q10_7?VOTE
           :: q11_7?VOTE
           :: q12_7?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_7?VOTE
           :: q2_7?VOTE
           :: q3_7?VOTE
           :: q4_7?VOTE
           :: q5_7?VOTE
           :: q6_7?VOTE
           :: q8_7?VOTE
           :: q9_7?VOTE
           :: q10_7?VOTE
           :: q11_7?VOTE
           :: q12_7?VOTE
           fi;
       };
       q7_1!VOTE;
       q7_2!VOTE;
       q7_3!VOTE;
       q7_4!VOTE;
       q7_5!VOTE;
       q7_6!VOTE;
       q7_8!VOTE;
       q7_9!VOTE;
       q7_10!VOTE;
       q7_11!VOTE;
       q7_12!VOTE;
    fi;
    done[6] = true
}

proctype Node8() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q8_1!VOTE;
       q8_2!VOTE;
       q8_3!VOTE;
       q8_4!VOTE;
       q8_5!VOTE;
       q8_6!VOTE;
       q8_7!VOTE;
       q8_9!VOTE;
       q8_10!VOTE;
       q8_11!VOTE;
       q8_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_8?VOTE
           :: q2_8?VOTE
           :: q3_8?VOTE
           :: q4_8?VOTE
           :: q5_8?VOTE
           :: q6_8?VOTE
           :: q7_8?VOTE
           :: q9_8?VOTE
           :: q10_8?VOTE
           :: q11_8?VOTE
           :: q12_8?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_8?VOTE
           :: q2_8?VOTE
           :: q3_8?VOTE
           :: q4_8?VOTE
           :: q5_8?VOTE
           :: q6_8?VOTE
           :: q7_8?VOTE
           :: q9_8?VOTE
           :: q10_8?VOTE
           :: q11_8?VOTE
           :: q12_8?VOTE
           fi;
       };
       q8_1!VOTE;
       q8_2!VOTE;
       q8_3!VOTE;
       q8_4!VOTE;
       q8_5!VOTE;
       q8_6!VOTE;
       q8_7!VOTE;
       q8_9!VOTE;
       q8_10!VOTE;
       q8_11!VOTE;
       q8_12!VOTE;
    fi;
    done[7] = true
}

proctype Node9() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q9_1!VOTE;
       q9_2!VOTE;
       q9_3!VOTE;
       q9_4!VOTE;
       q9_5!VOTE;
       q9_6!VOTE;
       q9_7!VOTE;
       q9_8!VOTE;
       q9_10!VOTE;
       q9_11!VOTE;
       q9_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_9?VOTE
           :: q2_9?VOTE
           :: q3_9?VOTE
           :: q4_9?VOTE
           :: q5_9?VOTE
           :: q6_9?VOTE
           :: q7_9?VOTE
           :: q8_9?VOTE
           :: q10_9?VOTE
           :: q11_9?VOTE
           :: q12_9?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_9?VOTE
           :: q2_9?VOTE
           :: q3_9?VOTE
           :: q4_9?VOTE
           :: q5_9?VOTE
           :: q6_9?VOTE
           :: q7_9?VOTE
           :: q8_9?VOTE
           :: q10_9?VOTE
           :: q11_9?VOTE
           :: q12_9?VOTE
           fi;
       };
       q9_1!VOTE;
       q9_2!VOTE;
       q9_3!VOTE;
       q9_4!VOTE;
       q9_5!VOTE;
       q9_6!VOTE;
       q9_7!VOTE;
       q9_8!VOTE;
       q9_10!VOTE;
       q9_11!VOTE;
       q9_12!VOTE;
    fi;
    done[8] = true
}

proctype Node10() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q10_1!VOTE;
       q10_2!VOTE;
       q10_3!VOTE;
       q10_4!VOTE;
       q10_5!VOTE;
       q10_6!VOTE;
       q10_7!VOTE;
       q10_8!VOTE;
       q10_9!VOTE;
       q10_11!VOTE;
       q10_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_10?VOTE
           :: q2_10?VOTE
           :: q3_10?VOTE
           :: q4_10?VOTE
           :: q5_10?VOTE
           :: q6_10?VOTE
           :: q7_10?VOTE
           :: q8_10?VOTE
           :: q9_10?VOTE
           :: q11_10?VOTE
           :: q12_10?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_10?VOTE
           :: q2_10?VOTE
           :: q3_10?VOTE
           :: q4_10?VOTE
           :: q5_10?VOTE
           :: q6_10?VOTE
           :: q7_10?VOTE
           :: q8_10?VOTE
           :: q9_10?VOTE
           :: q11_10?VOTE
           :: q12_10?VOTE
           fi;
       };
       q10_1!VOTE;
       q10_2!VOTE;
       q10_3!VOTE;
       q10_4!VOTE;
       q10_5!VOTE;
       q10_6!VOTE;
       q10_7!VOTE;
       q10_8!VOTE;
       q10_9!VOTE;
       q10_11!VOTE;
       q10_12!VOTE;
    fi;
    done[9] = true
}

proctype Node11() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q11_1!VOTE;
       q11_2!VOTE;
       q11_3!VOTE;
       q11_4!VOTE;
       q11_5!VOTE;
       q11_6!VOTE;
       q11_7!VOTE;
       q11_8!VOTE;
       q11_9!VOTE;
       q11_10!VOTE;
       q11_12!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_11?VOTE
           :: q2_11?VOTE
           :: q3_11?VOTE
           :: q4_11?VOTE
           :: q5_11?VOTE
           :: q6_11?VOTE
           :: q7_11?VOTE
           :: q8_11?VOTE
           :: q9_11?VOTE
           :: q10_11?VOTE
           :: q12_11?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_11?VOTE
           :: q2_11?VOTE
           :: q3_11?VOTE
           :: q4_11?VOTE
           :: q5_11?VOTE
           :: q6_11?VOTE
           :: q7_11?VOTE
           :: q8_11?VOTE
           :: q9_11?VOTE
           :: q10_11?VOTE
           :: q12_11?VOTE
           fi;
       };
       q11_1!VOTE;
       q11_2!VOTE;
       q11_3!VOTE;
       q11_4!VOTE;
       q11_5!VOTE;
       q11_6!VOTE;
       q11_7!VOTE;
       q11_8!VOTE;
       q11_9!VOTE;
       q11_10!VOTE;
       q11_12!VOTE;
    fi;
    done[10] = true
}

proctype Node12() {
    byte received;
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
       for (received : 1 .. THRESHOLD) {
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
       };
       q12_1!VOTE;
       q12_2!VOTE;
       q12_3!VOTE;
       q12_4!VOTE;
       q12_5!VOTE;
       q12_6!VOTE;
       q12_7!VOTE;
       q12_8!VOTE;
       q12_9!VOTE;
       q12_10!VOTE;
       q12_11!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_12?VOTE
           :: q2_12?VOTE
           :: q3_12?VOTE
           :: q4_12?VOTE
           :: q5_12?VOTE
           :: q6_12?VOTE
           :: q7_12?VOTE
           :: q8_12?VOTE
           :: q9_12?VOTE
           :: q10_12?VOTE
           :: q11_12?VOTE
           fi;
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_12?VOTE
           :: q2_12?VOTE
           :: q3_12?VOTE
           :: q4_12?VOTE
           :: q5_12?VOTE
           :: q6_12?VOTE
           :: q7_12?VOTE
           :: q8_12?VOTE
           :: q9_12?VOTE
           :: q10_12?VOTE
           :: q11_12?VOTE
           fi;
       };
       q12_1!VOTE;
       q12_2!VOTE;
       q12_3!VOTE;
       q12_4!VOTE;
       q12_5!VOTE;
       q12_6!VOTE;
       q12_7!VOTE;
       q12_8!VOTE;
       q12_9!VOTE;
       q12_10!VOTE;
       q12_11!VOTE;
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

ltl Agreement { [] (done[0] -> <> (done[1] && done[2] && done[3] && done[4] && done[5] && done[6] && done[7] && done[8] && done[9] && done[10] && done[11])) }
