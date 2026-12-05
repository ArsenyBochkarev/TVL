#define N 4
#define K 20
mtype = { CLAIM, STOP };
chan link1 = [K] of { mtype, byte };
chan link2 = [K] of { mtype, byte };
chan link3 = [K] of { mtype, byte };
chan link4 = [K] of { mtype, byte };
bool started[N];
bool elected[N], terminated[N];

proctype R1() {
    byte candidate;
    if
    :: atomic { started[0] = true; link1!CLAIM,1 }
    :: skip
    fi;
    do
    :: link4?CLAIM,candidate ->
        if
        :: candidate == 1 ->
            atomic { elected[0] = true; link1!STOP,0 };
            link4?STOP,0;
            break
        :: !started[0] || candidate > 1 -> link1!CLAIM,candidate
        :: else -> skip
        fi
    :: link4?STOP,0 -> link1!STOP,0; break
    od;
    terminated[0] = true
}

proctype R2() {
    byte candidate;
    if
    :: atomic { started[1] = true; link2!CLAIM,2 }
    :: skip
    fi;
    do
    :: link1?CLAIM,candidate ->
        if
        :: candidate == N -> skip
        :: candidate == 2 ->
            atomic { elected[1] = true; link2!STOP,0 };
            link1?STOP,0;
            break
        :: (!started[1] || candidate > 2) && !(candidate == N) -> link2!CLAIM,candidate
        :: else -> skip
        fi
    :: link1?STOP,0 -> link2!STOP,0; break
    od;
    terminated[1] = true
}

proctype R3() {
    byte candidate;
    if
    :: atomic { started[2] = true; link3!CLAIM,3 }
    :: skip
    fi;
    do
    :: link2?CLAIM,candidate ->
        if
        :: candidate == 3 ->
            atomic { elected[2] = true; link3!STOP,0 };
            link2?STOP,0;
            break
        :: !started[2] || candidate > 3 -> link3!CLAIM,candidate
        :: else -> skip
        fi
    :: link2?STOP,0 -> link3!STOP,0; break
    od;
    terminated[2] = true
}

proctype R4() {
    byte candidate;
    if
    :: atomic { started[3] = true; link4!CLAIM,4 }
    :: skip
    fi;
    do
    :: link3?CLAIM,candidate ->
        if
        :: candidate == 4 ->
            atomic { elected[3] = true; link4!STOP,0 };
            link3?STOP,0;
            break
        :: !started[3] || candidate > 4 -> link4!CLAIM,candidate
        :: else -> skip
        fi
    :: link3?STOP,0 -> link4!STOP,0; break
    od;
    terminated[3] = true
}

init {
    atomic {
        run R1();
        run R2();
        run R3();
        run R4();
    }
}

/* Property specifications */
#define SOME_ELECTED (elected[0] || elected[1] || elected[2] || elected[3])
#define ALL_DONE (terminated[0] && terminated[1] && terminated[2] && terminated[3])
#define SOME_STARTED (started[0] || started[1] || started[2] || started[3])

ltl SingleLeader { [] (elected[0] + elected[1] + elected[2] + elected[3] <= 1) }
ltl LeaderElected { [] (SOME_STARTED -> <> SOME_ELECTED) }
ltl MaxIdWins { [] (started[3] -> <> elected[3]) }
ltl ProtocolFinishes { [] (SOME_STARTED -> <> ALL_DONE) }
