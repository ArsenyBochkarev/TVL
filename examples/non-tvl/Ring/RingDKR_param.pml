#define N 4
#define K 20
mtype = { ONE, TWO, WIN };
chan link[N] = [K] of { mtype, byte };
bool elected[N], terminated[N];

proctype Participant(byte i; chan input, output) {
    byte first, second;
    mtype tag;
    output!ONE,(i+1);
    do
    :: input?ONE,first ->
        if
        :: first == (i+1) ->
            atomic { elected[i] = true; output!WIN,first };
            break
        :: else ->
            output!TWO,first;
            input?TWO,second;
            if
            :: first > (i+1) && second < first ->
                output!ONE,first;
                if
                :: first == N -> input?ONE,N; output!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: input?WIN,first ->
        atomic { elected[i] = (first == (i+1)); output!WIN,first };
        break
    od;
    do
    :: input?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[i] = (first == (i+1)); output!WIN,first };
            break
        :: else -> output!tag,first
        fi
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

ltl SingleLeader { [] (elected[0] + elected[1] + elected[2] + elected[3] <= 1) }
ltl LeaderElected { <> SOME_ELECTED }
ltl MaxIdIsLeader { <> elected[3] }
ltl ProtocolFinishes { <> ALL_DONE }
