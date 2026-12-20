#define N 12
#define K 20
mtype = { CLAIM, STOP };
chan link1 = [K] of { mtype, byte };
chan link2 = [K] of { mtype, byte };
chan link3 = [K] of { mtype, byte };
chan link4 = [K] of { mtype, byte };
chan link5 = [K] of { mtype, byte };
chan link6 = [K] of { mtype, byte };
chan link7 = [K] of { mtype, byte };
chan link8 = [K] of { mtype, byte };
chan link9 = [K] of { mtype, byte };
chan link10 = [K] of { mtype, byte };
chan link11 = [K] of { mtype, byte };
chan link12 = [K] of { mtype, byte };
bool started[N];
bool elected[N], terminated[N];

proctype R1() {
    byte candidate;
    if
    :: atomic { started[0] = true; link1!CLAIM,1 }
    :: skip
    fi;
    do
    :: link12?CLAIM,candidate ->
        if
        :: candidate == 1 ->
            atomic { elected[0] = true; link1!STOP,0 };
            link12?STOP,0;
            break
        :: !started[0] || candidate > 1 -> link1!CLAIM,candidate
        :: else -> skip
        fi
    :: link12?STOP,0 -> link1!STOP,0; break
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
        :: candidate == 2 ->
            atomic { elected[1] = true; link2!STOP,0 };
            link1?STOP,0;
            break
        :: !started[1] || candidate > 2 -> link2!CLAIM,candidate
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

proctype R5() {
    byte candidate;
    if
    :: atomic { started[4] = true; link5!CLAIM,5 }
    :: skip
    fi;
    do
    :: link4?CLAIM,candidate ->
        if
        :: candidate == 5 ->
            atomic { elected[4] = true; link5!STOP,0 };
            link4?STOP,0;
            break
        :: !started[4] || candidate > 5 -> link5!CLAIM,candidate
        :: else -> skip
        fi
    :: link4?STOP,0 -> link5!STOP,0; break
    od;
    terminated[4] = true
}

proctype R6() {
    byte candidate;
    if
    :: atomic { started[5] = true; link6!CLAIM,6 }
    :: skip
    fi;
    do
    :: link5?CLAIM,candidate ->
        if
        :: candidate == 6 ->
            atomic { elected[5] = true; link6!STOP,0 };
            link5?STOP,0;
            break
        :: !started[5] || candidate > 6 -> link6!CLAIM,candidate
        :: else -> skip
        fi
    :: link5?STOP,0 -> link6!STOP,0; break
    od;
    terminated[5] = true
}

proctype R7() {
    byte candidate;
    if
    :: atomic { started[6] = true; link7!CLAIM,7 }
    :: skip
    fi;
    do
    :: link6?CLAIM,candidate ->
        if
        :: candidate == 7 ->
            atomic { elected[6] = true; link7!STOP,0 };
            link6?STOP,0;
            break
        :: !started[6] || candidate > 7 -> link7!CLAIM,candidate
        :: else -> skip
        fi
    :: link6?STOP,0 -> link7!STOP,0; break
    od;
    terminated[6] = true
}

proctype R8() {
    byte candidate;
    if
    :: atomic { started[7] = true; link8!CLAIM,8 }
    :: skip
    fi;
    do
    :: link7?CLAIM,candidate ->
        if
        :: candidate == 8 ->
            atomic { elected[7] = true; link8!STOP,0 };
            link7?STOP,0;
            break
        :: !started[7] || candidate > 8 -> link8!CLAIM,candidate
        :: else -> skip
        fi
    :: link7?STOP,0 -> link8!STOP,0; break
    od;
    terminated[7] = true
}

proctype R9() {
    byte candidate;
    if
    :: atomic { started[8] = true; link9!CLAIM,9 }
    :: skip
    fi;
    do
    :: link8?CLAIM,candidate ->
        if
        :: candidate == 9 ->
            atomic { elected[8] = true; link9!STOP,0 };
            link8?STOP,0;
            break
        :: !started[8] || candidate > 9 -> link9!CLAIM,candidate
        :: else -> skip
        fi
    :: link8?STOP,0 -> link9!STOP,0; break
    od;
    terminated[8] = true
}

proctype R10() {
    byte candidate;
    if
    :: atomic { started[9] = true; link10!CLAIM,10 }
    :: skip
    fi;
    do
    :: link9?CLAIM,candidate ->
        if
        :: candidate == 10 ->
            atomic { elected[9] = true; link10!STOP,0 };
            link9?STOP,0;
            break
        :: !started[9] || candidate > 10 -> link10!CLAIM,candidate
        :: else -> skip
        fi
    :: link9?STOP,0 -> link10!STOP,0; break
    od;
    terminated[9] = true
}

proctype R11() {
    byte candidate;
    if
    :: atomic { started[10] = true; link11!CLAIM,11 }
    :: skip
    fi;
    do
    :: link10?CLAIM,candidate ->
        if
        :: candidate == 11 ->
            atomic { elected[10] = true; link11!STOP,0 };
            link10?STOP,0;
            break
        :: !started[10] || candidate > 11 -> link11!CLAIM,candidate
        :: else -> skip
        fi
    :: link10?STOP,0 -> link11!STOP,0; break
    od;
    terminated[10] = true
}

proctype R12() {
    byte candidate;
    if
    :: atomic { started[11] = true; link12!CLAIM,12 }
    :: skip
    fi;
    do
    :: link11?CLAIM,candidate ->
        if
        :: candidate == 12 ->
            atomic { elected[11] = true; link12!STOP,0 };
            link11?STOP,0;
            break
        :: !started[11] || candidate > 12 -> link12!CLAIM,candidate
        :: else -> skip
        fi
    :: link11?STOP,0 -> link12!STOP,0; break
    od;
    terminated[11] = true
}

init {
    atomic {
        run R1();
        run R2();
        run R3();
        run R4();
        run R5();
        run R6();
        run R7();
        run R8();
        run R9();
        run R10();
        run R11();
        run R12();
    }
}

/* Property specifications */
#define SOME_ELECTED (elected[0] || elected[1] || elected[2] || elected[3] || elected[4] || elected[5] || elected[6] || elected[7] || elected[8] || elected[9] || elected[10] || elected[11])
#define ALL_DONE (terminated[0] && terminated[1] && terminated[2] && terminated[3] && terminated[4] && terminated[5] && terminated[6] && terminated[7] && terminated[8] && terminated[9] && terminated[10] && terminated[11])
#define SOME_STARTED (started[0] || started[1] || started[2] || started[3] || started[4] || started[5] || started[6] || started[7] || started[8] || started[9] || started[10] || started[11])

ltl SingleLeader { [] (elected[0] + elected[1] + elected[2] + elected[3] + elected[4] + elected[5] + elected[6] + elected[7] + elected[8] + elected[9] + elected[10] + elected[11] <= 1) }
ltl LeaderElected { [] (SOME_STARTED -> <> SOME_ELECTED) }
ltl MaxIdWins { [] (started[11] -> <> elected[11]) }
ltl ProtocolFinishes { [] (SOME_STARTED -> <> ALL_DONE) }
