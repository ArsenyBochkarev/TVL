// Four actors. Each directed link has its own bounded queue.
#define K 20
mtype = { INIT, ECHO, VOTE };
#define link(s,r) channels[4*(s)+(r)]
chan channels[16] = [K] of { mtype };

/* Each actor records when it reaches its final control position */
bool done[4];

inline multicast(me, a, b, c, msg) {
    link(me,a)!msg;
    link(me,b)!msg;
    link(me,c)!msg
}

inline receive_one(me, a, b, c, msg) {
    if
    :: link(a,me)?msg
    :: link(b,me)?msg
    :: link(c,me)?msg
    fi
}

proctype Sender() {
    multicast(0, 1, 2, 3, INIT);
    if
    :: skip;
       receive_one(0, 1, 2, 3, ECHO);
       receive_one(0, 1, 2, 3, ECHO);
       multicast(0, 1, 2, 3, VOTE);
       receive_one(0, 1, 2, 3, VOTE);
       receive_one(0, 1, 2, 3, VOTE);
    :: skip;
       receive_one(0, 1, 2, 3, VOTE);
       do
       :: receive_one(0, 1, 2, 3, VOTE);
          multicast(0, 1, 2, 3, VOTE);
       od;
    fi;
    done[0] = true
}

proctype Receiver(byte me, a, b, c) {
    if
    :: skip;
       link(0,me)?INIT;
       multicast(me, a, b, c, ECHO);
       receive_one(me, a, b, c, ECHO);
       receive_one(me, a, b, c, ECHO);
       multicast(me, a, b, c, VOTE);
       receive_one(me, a, b, c, VOTE);
       receive_one(me, a, b, c, VOTE);
    :: skip;
       receive_one(me, a, b, c, VOTE);
       receive_one(me, a, b, c, VOTE);
       multicast(me, a, b, c, VOTE);
    fi;
    done[me] = true
}

init {
    atomic {
        run Sender();
        run Receiver(1, 0, 2, 3);
        run Receiver(2, 0, 1, 3);
        run Receiver(3, 0, 1, 2);
    }
}

ltl Agreement { [] (done[0] -> <> (done[1] && done[2] && done[3])) }
