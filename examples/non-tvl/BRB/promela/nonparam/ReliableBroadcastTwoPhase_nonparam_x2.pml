// 8 actors. Each directed link has its own bounded queue.
#define K 20
#define THRESHOLD 6
mtype = { INIT, ECHO, VOTE };
chan q1_2 = [K] of { mtype };
chan q1_3 = [K] of { mtype };
chan q1_4 = [K] of { mtype };
chan q1_5 = [K] of { mtype };
chan q1_6 = [K] of { mtype };
chan q1_7 = [K] of { mtype };
chan q1_8 = [K] of { mtype };
chan q2_1 = [K] of { mtype };
chan q2_3 = [K] of { mtype };
chan q2_4 = [K] of { mtype };
chan q2_5 = [K] of { mtype };
chan q2_6 = [K] of { mtype };
chan q2_7 = [K] of { mtype };
chan q2_8 = [K] of { mtype };
chan q3_1 = [K] of { mtype };
chan q3_2 = [K] of { mtype };
chan q3_4 = [K] of { mtype };
chan q3_5 = [K] of { mtype };
chan q3_6 = [K] of { mtype };
chan q3_7 = [K] of { mtype };
chan q3_8 = [K] of { mtype };
chan q4_1 = [K] of { mtype };
chan q4_2 = [K] of { mtype };
chan q4_3 = [K] of { mtype };
chan q4_5 = [K] of { mtype };
chan q4_6 = [K] of { mtype };
chan q4_7 = [K] of { mtype };
chan q4_8 = [K] of { mtype };
chan q5_1 = [K] of { mtype };
chan q5_2 = [K] of { mtype };
chan q5_3 = [K] of { mtype };
chan q5_4 = [K] of { mtype };
chan q5_6 = [K] of { mtype };
chan q5_7 = [K] of { mtype };
chan q5_8 = [K] of { mtype };
chan q6_1 = [K] of { mtype };
chan q6_2 = [K] of { mtype };
chan q6_3 = [K] of { mtype };
chan q6_4 = [K] of { mtype };
chan q6_5 = [K] of { mtype };
chan q6_7 = [K] of { mtype };
chan q6_8 = [K] of { mtype };
chan q7_1 = [K] of { mtype };
chan q7_2 = [K] of { mtype };
chan q7_3 = [K] of { mtype };
chan q7_4 = [K] of { mtype };
chan q7_5 = [K] of { mtype };
chan q7_6 = [K] of { mtype };
chan q7_8 = [K] of { mtype };
chan q8_1 = [K] of { mtype };
chan q8_2 = [K] of { mtype };
chan q8_3 = [K] of { mtype };
chan q8_4 = [K] of { mtype };
chan q8_5 = [K] of { mtype };
chan q8_6 = [K] of { mtype };
chan q8_7 = [K] of { mtype };

/* Each actor records when it reaches its final control position */
bool done[8];

proctype Node1() {
    byte received;
    q1_2!INIT;
    q1_3!INIT;
    q1_4!INIT;
    q1_5!INIT;
    q1_6!INIT;
    q1_7!INIT;
    q1_8!INIT;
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
           fi;
       };
       q1_2!VOTE;
       q1_3!VOTE;
       q1_4!VOTE;
       q1_5!VOTE;
       q1_6!VOTE;
       q1_7!VOTE;
       q1_8!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q2_1?VOTE
           :: q3_1?VOTE
           :: q4_1?VOTE
           :: q5_1?VOTE
           :: q6_1?VOTE
           :: q7_1?VOTE
           :: q8_1?VOTE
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
          fi;
          q1_2!VOTE;
          q1_3!VOTE;
          q1_4!VOTE;
          q1_5!VOTE;
          q1_6!VOTE;
          q1_7!VOTE;
          q1_8!VOTE;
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
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_2?ECHO
           :: q3_2?ECHO
           :: q4_2?ECHO
           :: q5_2?ECHO
           :: q6_2?ECHO
           :: q7_2?ECHO
           :: q8_2?ECHO
           fi;
       };
       q2_1!VOTE;
       q2_3!VOTE;
       q2_4!VOTE;
       q2_5!VOTE;
       q2_6!VOTE;
       q2_7!VOTE;
       q2_8!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_2?VOTE
           :: q3_2?VOTE
           :: q4_2?VOTE
           :: q5_2?VOTE
           :: q6_2?VOTE
           :: q7_2?VOTE
           :: q8_2?VOTE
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
           fi;
       };
       q2_1!VOTE;
       q2_3!VOTE;
       q2_4!VOTE;
       q2_5!VOTE;
       q2_6!VOTE;
       q2_7!VOTE;
       q2_8!VOTE;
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
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_3?ECHO
           :: q2_3?ECHO
           :: q4_3?ECHO
           :: q5_3?ECHO
           :: q6_3?ECHO
           :: q7_3?ECHO
           :: q8_3?ECHO
           fi;
       };
       q3_1!VOTE;
       q3_2!VOTE;
       q3_4!VOTE;
       q3_5!VOTE;
       q3_6!VOTE;
       q3_7!VOTE;
       q3_8!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_3?VOTE
           :: q2_3?VOTE
           :: q4_3?VOTE
           :: q5_3?VOTE
           :: q6_3?VOTE
           :: q7_3?VOTE
           :: q8_3?VOTE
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
           fi;
       };
       q3_1!VOTE;
       q3_2!VOTE;
       q3_4!VOTE;
       q3_5!VOTE;
       q3_6!VOTE;
       q3_7!VOTE;
       q3_8!VOTE;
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
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_4?ECHO
           :: q2_4?ECHO
           :: q3_4?ECHO
           :: q5_4?ECHO
           :: q6_4?ECHO
           :: q7_4?ECHO
           :: q8_4?ECHO
           fi;
       };
       q4_1!VOTE;
       q4_2!VOTE;
       q4_3!VOTE;
       q4_5!VOTE;
       q4_6!VOTE;
       q4_7!VOTE;
       q4_8!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_4?VOTE
           :: q2_4?VOTE
           :: q3_4?VOTE
           :: q5_4?VOTE
           :: q6_4?VOTE
           :: q7_4?VOTE
           :: q8_4?VOTE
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
           fi;
       };
       q4_1!VOTE;
       q4_2!VOTE;
       q4_3!VOTE;
       q4_5!VOTE;
       q4_6!VOTE;
       q4_7!VOTE;
       q4_8!VOTE;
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
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_5?ECHO
           :: q2_5?ECHO
           :: q3_5?ECHO
           :: q4_5?ECHO
           :: q6_5?ECHO
           :: q7_5?ECHO
           :: q8_5?ECHO
           fi;
       };
       q5_1!VOTE;
       q5_2!VOTE;
       q5_3!VOTE;
       q5_4!VOTE;
       q5_6!VOTE;
       q5_7!VOTE;
       q5_8!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_5?VOTE
           :: q2_5?VOTE
           :: q3_5?VOTE
           :: q4_5?VOTE
           :: q6_5?VOTE
           :: q7_5?VOTE
           :: q8_5?VOTE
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
           fi;
       };
       q5_1!VOTE;
       q5_2!VOTE;
       q5_3!VOTE;
       q5_4!VOTE;
       q5_6!VOTE;
       q5_7!VOTE;
       q5_8!VOTE;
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
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_6?ECHO
           :: q2_6?ECHO
           :: q3_6?ECHO
           :: q4_6?ECHO
           :: q5_6?ECHO
           :: q7_6?ECHO
           :: q8_6?ECHO
           fi;
       };
       q6_1!VOTE;
       q6_2!VOTE;
       q6_3!VOTE;
       q6_4!VOTE;
       q6_5!VOTE;
       q6_7!VOTE;
       q6_8!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_6?VOTE
           :: q2_6?VOTE
           :: q3_6?VOTE
           :: q4_6?VOTE
           :: q5_6?VOTE
           :: q7_6?VOTE
           :: q8_6?VOTE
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
           fi;
       };
       q6_1!VOTE;
       q6_2!VOTE;
       q6_3!VOTE;
       q6_4!VOTE;
       q6_5!VOTE;
       q6_7!VOTE;
       q6_8!VOTE;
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
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_7?ECHO
           :: q2_7?ECHO
           :: q3_7?ECHO
           :: q4_7?ECHO
           :: q5_7?ECHO
           :: q6_7?ECHO
           :: q8_7?ECHO
           fi;
       };
       q7_1!VOTE;
       q7_2!VOTE;
       q7_3!VOTE;
       q7_4!VOTE;
       q7_5!VOTE;
       q7_6!VOTE;
       q7_8!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_7?VOTE
           :: q2_7?VOTE
           :: q3_7?VOTE
           :: q4_7?VOTE
           :: q5_7?VOTE
           :: q6_7?VOTE
           :: q8_7?VOTE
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
           fi;
       };
       q7_1!VOTE;
       q7_2!VOTE;
       q7_3!VOTE;
       q7_4!VOTE;
       q7_5!VOTE;
       q7_6!VOTE;
       q7_8!VOTE;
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
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_8?ECHO
           :: q2_8?ECHO
           :: q3_8?ECHO
           :: q4_8?ECHO
           :: q5_8?ECHO
           :: q6_8?ECHO
           :: q7_8?ECHO
           fi;
       };
       q8_1!VOTE;
       q8_2!VOTE;
       q8_3!VOTE;
       q8_4!VOTE;
       q8_5!VOTE;
       q8_6!VOTE;
       q8_7!VOTE;
       for (received : 1 .. THRESHOLD) {
           if
           :: q1_8?VOTE
           :: q2_8?VOTE
           :: q3_8?VOTE
           :: q4_8?VOTE
           :: q5_8?VOTE
           :: q6_8?VOTE
           :: q7_8?VOTE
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
           fi;
       };
       q8_1!VOTE;
       q8_2!VOTE;
       q8_3!VOTE;
       q8_4!VOTE;
       q8_5!VOTE;
       q8_6!VOTE;
       q8_7!VOTE;
    fi;
    done[7] = true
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
    }
}

ltl Agreement { [] (done[0] -> <> (done[1] && done[2] && done[3] && done[4] && done[5] && done[6] && done[7])) }
