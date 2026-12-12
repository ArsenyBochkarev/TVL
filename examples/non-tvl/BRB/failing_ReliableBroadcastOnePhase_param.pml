// Four actors. Each directed link has its own bounded queue.
#define K 20
mtype = { INIT, ECHO };
#define link(s,r) channels[4*(s)+(r)]
chan channels[16] = [K] of { mtype };

/* Each actor records when it reaches its final control position */
bool done[4];
bool initiated, idle_start;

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
    if
    :: initiated = true;
       multicast(0, 1, 2, 3, INIT);
       multicast(0, 1, 2, 3, ECHO);
       receive_one(0, 1, 2, 3, ECHO);
       receive_one(0, 1, 2, 3, ECHO);
       receive_one(0, 1, 2, 3, ECHO);
       receive_one(0, 1, 2, 3, ECHO);
    :: idle_start = true;
       receive_one(0, 1, 2, 3, ECHO);
       receive_one(0, 1, 2, 3, ECHO);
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
    :: skip;
       if
       :: link(a,me)?ECHO
       :: link(b,me)?ECHO
       :: link(c,me)?ECHO
       :: link(0,me)?INIT
       fi;
       if
       :: link(a,me)?ECHO
       :: link(b,me)?ECHO
       :: link(c,me)?ECHO
       :: link(0,me)?INIT
       fi;
       multicast(me, a, b, c, ECHO);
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

#define any_done (done[0] || done[1] || done[2] || done[3])
#define all_done (done[0] && done[1] && done[2] && done[3])

ltl Relay { [] (any_done -> <> all_done) }
ltl Correctness { [] (initiated -> <> all_done) }
ltl Unforgeability { [] (idle_start -> [] !any_done) }
