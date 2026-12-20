#define N 12
#define K 20
mtype = { CLAIM, STOP };
chan link[N] = [K] of { mtype, byte };
bool started[N];
bool elected[N], terminated[N];

proctype Participant(byte i; chan input, output) {
    byte candidate;
    if
    :: atomic { started[i] = true; output!CLAIM,(i+1) }
    :: skip
    fi;
    do
    :: input?CLAIM,candidate ->
        if
        :: candidate == (i+1) ->
            atomic { elected[i] = true; output!STOP,0 };
            input?STOP,0;
            break
        :: !started[i] || candidate > (i+1) -> output!CLAIM,candidate
        :: else -> skip
        fi
    :: input?STOP,0 -> output!STOP,0; break
    od;
    terminated[i] = true
}

init {
    atomic {
        byte i;
        for (i : 0 .. N-1) {
            run Participant(i, link[(i+N-1)%N], link[i])
        }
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
