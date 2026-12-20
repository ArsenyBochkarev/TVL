// 8 actors. Each directed link has its own bounded queue.
#define K 20
mtype = { INIT, ECHO };
#define link(s,r) channels[8*(s)+(r)]
chan channels[64] = [K] of { mtype };

/* Each actor records when it reaches its final control position */
bool done[8];
bool initiated, idle_start;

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
    if
    :: initiated = true;
       multicast(0, 1, 2, 3, 4, 5, 6, 7, INIT);
       multicast(0, 1, 2, 3, 4, 5, 6, 7, ECHO);
       receive_one(0, 1, 2, 3, 4, 5, 6, 7, ECHO);
       receive_one(0, 1, 2, 3, 4, 5, 6, 7, ECHO);
    :: idle_start = true;
       receive_one(0, 1, 2, 3, 4, 5, 6, 7, ECHO);
       receive_one(0, 1, 2, 3, 4, 5, 6, 7, ECHO);
    fi;
    done[0] = true
}

proctype Receiver(byte me, a, b, c, d, e, f, g) {
    if
    :: skip;
       link(0,me)?INIT;
       multicast(me, a, b, c, d, e, f, g, ECHO);
       receive_one(me, a, b, c, d, e, f, g, ECHO);
       receive_one(me, a, b, c, d, e, f, g, ECHO);
    :: skip;
       if
       :: link(a,me)?ECHO
       :: link(b,me)?ECHO
       :: link(c,me)?ECHO
       :: link(d,me)?ECHO
       :: link(e,me)?ECHO
       :: link(f,me)?ECHO
       :: link(g,me)?ECHO
       :: link(0,me)?INIT
       fi;
       if
       :: link(a,me)?ECHO
       :: link(b,me)?ECHO
       :: link(c,me)?ECHO
       :: link(d,me)?ECHO
       :: link(e,me)?ECHO
       :: link(f,me)?ECHO
       :: link(g,me)?ECHO
       :: link(0,me)?INIT
       fi;
       multicast(me, a, b, c, d, e, f, g, ECHO);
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

#define any_done (done[0] || done[1] || done[2] || done[3] || done[4] || done[5] || done[6] || done[7])
#define all_done (done[0] && done[1] && done[2] && done[3] && done[4] && done[5] && done[6] && done[7])

ltl Relay { [] (any_done -> <> all_done) }
ltl Correctness { [] (initiated -> <> all_done) }
ltl Unforgeability { [] (idle_start -> [] !any_done) }
