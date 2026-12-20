// 8 actors. Each directed link has its own bounded queue.
#define K 20
#define THRESHOLD 6
mtype = { INIT, ECHO, VOTE };
#define link(s,r) channels[8*(s)+(r)]
chan channels[64] = [K] of { mtype };

/* Each actor records when it reaches its final control position */
bool done[8];

inline multicast(me, a, b, c, d, e, f, g, msg) {
    link(me,a)!msg;
    link(me,b)!msg;
    link(me,c)!msg;
    link(me,d)!msg;
    link(me,e)!msg;
    link(me,f)!msg;
    link(me,g)!msg
}

inline receive_one(me, a, b, c, d, e, f, g, msg) {
    if
    :: link(a,me)?msg
    :: link(b,me)?msg
    :: link(c,me)?msg
    :: link(d,me)?msg
    :: link(e,me)?msg
    :: link(f,me)?msg
    :: link(g,me)?msg
    fi
}

proctype Sender() {
    byte received;
    multicast(0, 1, 2, 3, 4, 5, 6, 7, INIT);
    if
    :: skip;
       for (received : 1 .. THRESHOLD) {
           receive_one(0, 1, 2, 3, 4, 5, 6, 7, ECHO);
       };
       multicast(0, 1, 2, 3, 4, 5, 6, 7, VOTE);
       for (received : 1 .. THRESHOLD) {
           receive_one(0, 1, 2, 3, 4, 5, 6, 7, VOTE);
       };
    :: skip;
       for (received : 1 .. THRESHOLD - 1) {
           receive_one(0, 1, 2, 3, 4, 5, 6, 7, VOTE);
       };
       do
       :: receive_one(0, 1, 2, 3, 4, 5, 6, 7, VOTE);
          multicast(0, 1, 2, 3, 4, 5, 6, 7, VOTE);
       od;
    fi;
    done[0] = true
}

proctype Receiver(byte me, a, b, c, d, e, f, g) {
    byte received;
    if
    :: skip;
       link(0,me)?INIT;
       multicast(me, a, b, c, d, e, f, g, ECHO);
       for (received : 1 .. THRESHOLD) {
           receive_one(me, a, b, c, d, e, f, g, ECHO);
       };
       multicast(me, a, b, c, d, e, f, g, VOTE);
       for (received : 1 .. THRESHOLD) {
           receive_one(me, a, b, c, d, e, f, g, VOTE);
       };
    :: skip;
       for (received : 1 .. THRESHOLD) {
           receive_one(me, a, b, c, d, e, f, g, VOTE);
       };
       multicast(me, a, b, c, d, e, f, g, VOTE);
    fi;
    done[me] = true
}

init {
    atomic {
        run Sender();
        run Receiver(1, 0, 2, 3, 4, 5, 6, 7);
        run Receiver(2, 0, 1, 3, 4, 5, 6, 7);
        run Receiver(3, 0, 1, 2, 4, 5, 6, 7);
        run Receiver(4, 0, 1, 2, 3, 5, 6, 7);
        run Receiver(5, 0, 1, 2, 3, 4, 6, 7);
        run Receiver(6, 0, 1, 2, 3, 4, 5, 7);
        run Receiver(7, 0, 1, 2, 3, 4, 5, 6);
    }
}

ltl Agreement { [] (done[0] -> <> (done[1] && done[2] && done[3] && done[4] && done[5] && done[6] && done[7])) }
