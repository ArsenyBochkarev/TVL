// Four actors. Each directed link has its own bounded queue.
#define K 20
mtype = { INIT, ECHO, VOTE };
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

proctype Node1() {
    q12!INIT;
    q13!INIT;
    q14!INIT;
    if
    :: skip;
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
       q12!VOTE;
       q13!VOTE;
       q14!VOTE;
       if
       :: q21?VOTE
       :: q31?VOTE
       :: q41?VOTE
       fi;
       if
       :: q21?VOTE
       :: q31?VOTE
       :: q41?VOTE
       fi;
    :: skip;
       if
       :: q21?VOTE
       :: q31?VOTE
       :: q41?VOTE
       fi;
       do
       :: if
          :: q21?VOTE
          :: q31?VOTE
          :: q41?VOTE
          fi;
          q12!VOTE;
          q13!VOTE;
          q14!VOTE;
       od;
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
       q21!VOTE;
       q23!VOTE;
       q24!VOTE;
       if
       :: q12?VOTE
       :: q32?VOTE
       :: q42?VOTE
       fi;
       if
       :: q12?VOTE
       :: q32?VOTE
       :: q42?VOTE
       fi;
    :: skip;
       if
       :: q12?VOTE
       :: q32?VOTE
       :: q42?VOTE
       fi;
       if
       :: q12?VOTE
       :: q32?VOTE
       :: q42?VOTE
       fi;
       q21!VOTE;
       q23!VOTE;
       q24!VOTE;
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
       q31!VOTE;
       q32!VOTE;
       q34!VOTE;
       if
       :: q13?VOTE
       :: q23?VOTE
       :: q43?VOTE
       fi;
       if
       :: q13?VOTE
       :: q23?VOTE
       :: q43?VOTE
       fi;
    :: skip;
       if
       :: q13?VOTE
       :: q23?VOTE
       :: q43?VOTE
       fi;
       if
       :: q13?VOTE
       :: q23?VOTE
       :: q43?VOTE
       fi;
       q31!VOTE;
       q32!VOTE;
       q34!VOTE;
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
       q41!VOTE;
       q42!VOTE;
       q43!VOTE;
       if
       :: q14?VOTE
       :: q24?VOTE
       :: q34?VOTE
       fi;
       if
       :: q14?VOTE
       :: q24?VOTE
       :: q34?VOTE
       fi;
    :: skip;
       if
       :: q14?VOTE
       :: q24?VOTE
       :: q34?VOTE
       fi;
       if
       :: q14?VOTE
       :: q24?VOTE
       :: q34?VOTE
       fi;
       q41!VOTE;
       q42!VOTE;
       q43!VOTE;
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

ltl Agreement { [] (done[0] -> <> (done[1] && done[2] && done[3])) }
