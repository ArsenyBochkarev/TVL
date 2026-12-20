// Four actors. Each directed link has its own bounded queue.
#define K 20
mtype = { INIT, ECHO };
chan q12 = [K] of { mtype };
chan q13 = [K] of { mtype };
chan q14 = [K] of { mtype };
chan q21 = [K] of { mtype };
chan q23 = [K] of { mtype };
chan q24 = [K] of { mtype };
chan q31 = [K] of { mtype };
chan q32 = [K] of { mtype };
chan q34 = [K] of { mtype };
chan q41 = [K] of { mtype };
chan q42 = [K] of { mtype };
chan q43 = [K] of { mtype };

/* Each actor records when it reaches its final control position */
bool done[4];
bool initiated, idle_start;

proctype Node1() {
    if
    :: initiated = true;
       q12!INIT;
       q13!INIT;
       q14!INIT;
       q12!ECHO;
       q13!ECHO;
       q14!ECHO;
       if
       :: q21?ECHO
       :: q31?ECHO
       :: q41?ECHO
       fi;
       if
       :: q21?ECHO
       :: q31?ECHO
       :: q41?ECHO
       fi;
       if
       :: q21?ECHO
       :: q31?ECHO
       :: q41?ECHO
       fi;
       if
       :: q21?ECHO
       :: q31?ECHO
       :: q41?ECHO
       fi;
    :: idle_start = true;
       if
       :: q21?ECHO
       :: q31?ECHO
       :: q41?ECHO
       fi;
       if
       :: q21?ECHO
       :: q31?ECHO
       :: q41?ECHO
       fi;
    fi;
    done[0] = true
}

proctype Node2() {
    if
    :: skip;
       q12?INIT;
       q21!ECHO;
       q23!ECHO;
       q24!ECHO;
       if
       :: q12?ECHO
       :: q32?ECHO
       :: q42?ECHO
       fi;
       if
       :: q12?ECHO
       :: q32?ECHO
       :: q42?ECHO
       fi;
    :: skip;
       if
       :: q12?ECHO
       :: q32?ECHO
       :: q42?ECHO
       :: q12?INIT
       fi;
       if
       :: q12?ECHO
       :: q32?ECHO
       :: q42?ECHO
       :: q12?INIT
       fi;
       q21!ECHO;
       q23!ECHO;
       q24!ECHO;
    fi;
    done[1] = true
}

proctype Node3() {
    if
    :: skip;
       q13?INIT;
       q31!ECHO;
       q32!ECHO;
       q34!ECHO;
       if
       :: q13?ECHO
       :: q23?ECHO
       :: q43?ECHO
       fi;
       if
       :: q13?ECHO
       :: q23?ECHO
       :: q43?ECHO
       fi;
    :: skip;
       if
       :: q13?ECHO
       :: q23?ECHO
       :: q43?ECHO
       :: q13?INIT
       fi;
       if
       :: q13?ECHO
       :: q23?ECHO
       :: q43?ECHO
       :: q13?INIT
       fi;
       q31!ECHO;
       q32!ECHO;
       q34!ECHO;
    fi;
    done[2] = true
}

proctype Node4() {
    if
    :: skip;
       q14?INIT;
       q41!ECHO;
       q42!ECHO;
       q43!ECHO;
       if
       :: q14?ECHO
       :: q24?ECHO
       :: q34?ECHO
       fi;
       if
       :: q14?ECHO
       :: q24?ECHO
       :: q34?ECHO
       fi;
    :: skip;
       if
       :: q14?ECHO
       :: q24?ECHO
       :: q34?ECHO
       :: q14?INIT
       fi;
       if
       :: q14?ECHO
       :: q24?ECHO
       :: q34?ECHO
       :: q14?INIT
       fi;
       q41!ECHO;
       q42!ECHO;
       q43!ECHO;
    fi;
    done[3] = true
}

init {
    atomic {
        run Node1();
        run Node2();
        run Node3();
        run Node4();
    }
}

#define any_done (done[0] || done[1] || done[2] || done[3])
#define all_done (done[0] && done[1] && done[2] && done[3])

ltl Relay { [] (any_done -> <> all_done) }
ltl Correctness { [] (initiated -> <> all_done) }
ltl Unforgeability { [] (idle_start -> [] !any_done) }
