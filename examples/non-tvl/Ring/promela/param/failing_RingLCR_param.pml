#define N 4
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
        :: (i == 1 && candidate == N) -> skip
        :: candidate == (i+1) ->
            atomic { elected[i] = true; output!STOP,0 };
            input?STOP,0;
            break
        :: (!started[i] || candidate > (i+1)) && !((i == 1 && candidate == N)) -> output!CLAIM,candidate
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
#define SOME_ELECTED (elected[0] || elected[1] || elected[2] || elected[3])
#define ALL_DONE (terminated[0] && terminated[1] && terminated[2] && terminated[3])
#define SOME_STARTED (started[0] || started[1] || started[2] || started[3])

ltl SingleLeader { [] (elected[0] + elected[1] + elected[2] + elected[3] <= 1) }
ltl LeaderElected { [] (SOME_STARTED -> <> SOME_ELECTED) }
ltl MaxIdWins { [] (started[3] -> <> elected[3]) }
ltl ProtocolFinishes { [] (SOME_STARTED -> <> ALL_DONE) }
