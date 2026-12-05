#define N 4
#define K 20
mtype = { ONE, TWO, WIN };
chan link1 = [K] of { mtype, byte };
chan link2 = [K] of { mtype, byte };
chan link3 = [K] of { mtype, byte };
chan link4 = [K] of { mtype, byte };
bool elected[N], terminated[N];

proctype R1() {
    byte first, second;
    mtype tag;
    link1!ONE,1;
    do
    :: link4?ONE,first ->
        if
        :: first == 1 ->
            atomic { elected[0] = true; link1!WIN,first };
            break
        :: else ->
            link1!TWO,first;
            link4?TWO,second;
            if
            :: first > 1 && second < first ->
                link1!ONE,first;
                if
                :: first == N -> link4?ONE,N; link1!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link4?WIN,first ->
        atomic { elected[0] = (first == 1); link1!WIN,first };
        break
    od;
    do
    :: link4?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[0] = (first == 1); link1!WIN,first };
            break
        :: else -> link1!tag,first
        fi
    od;
    terminated[0] = true
}

proctype R2() {
    byte first, second;
    mtype tag;
    link2!ONE,2;
    do
    :: link1?ONE,first ->
        if
        :: first == 2 ->
            atomic { elected[1] = true; link2!WIN,first };
            break
        :: else ->
            link2!TWO,first;
            link1?TWO,second;
            if
            :: first > 2 && second < first ->
                link2!ONE,first;
                if
                :: first == N -> link1?ONE,N; link2!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link1?WIN,first ->
        atomic { elected[1] = (first == 2); link2!WIN,first };
        break
    od;
    do
    :: link1?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[1] = (first == 2); link2!WIN,first };
            break
        :: else -> link2!tag,first
        fi
    od;
    terminated[1] = true
}

proctype R3() {
    byte first, second;
    mtype tag;
    link3!ONE,3;
    do
    :: link2?ONE,first ->
        if
        :: first == 3 ->
            atomic { elected[2] = true; link3!WIN,first };
            break
        :: else ->
            link3!TWO,first;
            link2?TWO,second;
            if
            :: first > 3 && second < first ->
                link3!ONE,first;
                if
                :: first == N -> link2?ONE,N; link3!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link2?WIN,first ->
        atomic { elected[2] = (first == 3); link3!WIN,first };
        break
    od;
    do
    :: link2?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[2] = (first == 3); link3!WIN,first };
            break
        :: else -> link3!tag,first
        fi
    od;
    terminated[2] = true
}

proctype R4() {
    byte first, second;
    mtype tag;
    link4!ONE,4;
    do
    :: link3?ONE,first ->
        if
        :: first == 4 ->
            atomic { elected[3] = true; link4!WIN,first };
            break
        :: else ->
            link4!TWO,first;
            link3?TWO,second;
            if
            :: first > 4 && second < first ->
                link4!ONE,first;
                if
                :: first == N -> link3?ONE,N; link4!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link3?WIN,first ->
        atomic { elected[3] = (first == 4); link4!WIN,first };
        break
    od;
    do
    :: link3?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[3] = (first == 4); link4!WIN,first };
            break
        :: else -> link4!tag,first
        fi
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

ltl SingleLeader { [] (elected[0] + elected[1] + elected[2] + elected[3] <= 1) }
ltl LeaderElected { <> SOME_ELECTED }
ltl MaxIdIsLeader { <> elected[3] }
ltl ProtocolFinishes { <> ALL_DONE }
