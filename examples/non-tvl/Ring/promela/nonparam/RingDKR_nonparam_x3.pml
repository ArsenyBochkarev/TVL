#define N 12
#define K 20
mtype = { ONE, TWO, WIN };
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
bool elected[N], terminated[N];

proctype R1() {
    byte first, second;
    mtype tag;
    link1!ONE,1;
    do
    :: link12?ONE,first ->
        if
        :: first == 1 ->
            atomic { elected[0] = true; link1!WIN,first };
            break
        :: else ->
            link1!TWO,first;
            link12?TWO,second;
            if
            :: first > 1 && second < first ->
                link1!ONE,first;
                if
                :: first == N -> link12?ONE,N; link1!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link12?WIN,first ->
        atomic { elected[0] = (first == 1); link1!WIN,first };
        break
    od;
    do
    :: link12?tag,first ->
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

proctype R5() {
    byte first, second;
    mtype tag;
    link5!ONE,5;
    do
    :: link4?ONE,first ->
        if
        :: first == 5 ->
            atomic { elected[4] = true; link5!WIN,first };
            break
        :: else ->
            link5!TWO,first;
            link4?TWO,second;
            if
            :: first > 5 && second < first ->
                link5!ONE,first;
                if
                :: first == N -> link4?ONE,N; link5!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link4?WIN,first ->
        atomic { elected[4] = (first == 5); link5!WIN,first };
        break
    od;
    do
    :: link4?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[4] = (first == 5); link5!WIN,first };
            break
        :: else -> link5!tag,first
        fi
    od;
    terminated[4] = true
}

proctype R6() {
    byte first, second;
    mtype tag;
    link6!ONE,6;
    do
    :: link5?ONE,first ->
        if
        :: first == 6 ->
            atomic { elected[5] = true; link6!WIN,first };
            break
        :: else ->
            link6!TWO,first;
            link5?TWO,second;
            if
            :: first > 6 && second < first ->
                link6!ONE,first;
                if
                :: first == N -> link5?ONE,N; link6!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link5?WIN,first ->
        atomic { elected[5] = (first == 6); link6!WIN,first };
        break
    od;
    do
    :: link5?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[5] = (first == 6); link6!WIN,first };
            break
        :: else -> link6!tag,first
        fi
    od;
    terminated[5] = true
}

proctype R7() {
    byte first, second;
    mtype tag;
    link7!ONE,7;
    do
    :: link6?ONE,first ->
        if
        :: first == 7 ->
            atomic { elected[6] = true; link7!WIN,first };
            break
        :: else ->
            link7!TWO,first;
            link6?TWO,second;
            if
            :: first > 7 && second < first ->
                link7!ONE,first;
                if
                :: first == N -> link6?ONE,N; link7!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link6?WIN,first ->
        atomic { elected[6] = (first == 7); link7!WIN,first };
        break
    od;
    do
    :: link6?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[6] = (first == 7); link7!WIN,first };
            break
        :: else -> link7!tag,first
        fi
    od;
    terminated[6] = true
}

proctype R8() {
    byte first, second;
    mtype tag;
    link8!ONE,8;
    do
    :: link7?ONE,first ->
        if
        :: first == 8 ->
            atomic { elected[7] = true; link8!WIN,first };
            break
        :: else ->
            link8!TWO,first;
            link7?TWO,second;
            if
            :: first > 8 && second < first ->
                link8!ONE,first;
                if
                :: first == N -> link7?ONE,N; link8!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link7?WIN,first ->
        atomic { elected[7] = (first == 8); link8!WIN,first };
        break
    od;
    do
    :: link7?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[7] = (first == 8); link8!WIN,first };
            break
        :: else -> link8!tag,first
        fi
    od;
    terminated[7] = true
}

proctype R9() {
    byte first, second;
    mtype tag;
    link9!ONE,9;
    do
    :: link8?ONE,first ->
        if
        :: first == 9 ->
            atomic { elected[8] = true; link9!WIN,first };
            break
        :: else ->
            link9!TWO,first;
            link8?TWO,second;
            if
            :: first > 9 && second < first ->
                link9!ONE,first;
                if
                :: first == N -> link8?ONE,N; link9!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link8?WIN,first ->
        atomic { elected[8] = (first == 9); link9!WIN,first };
        break
    od;
    do
    :: link8?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[8] = (first == 9); link9!WIN,first };
            break
        :: else -> link9!tag,first
        fi
    od;
    terminated[8] = true
}

proctype R10() {
    byte first, second;
    mtype tag;
    link10!ONE,10;
    do
    :: link9?ONE,first ->
        if
        :: first == 10 ->
            atomic { elected[9] = true; link10!WIN,first };
            break
        :: else ->
            link10!TWO,first;
            link9?TWO,second;
            if
            :: first > 10 && second < first ->
                link10!ONE,first;
                if
                :: first == N -> link9?ONE,N; link10!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link9?WIN,first ->
        atomic { elected[9] = (first == 10); link10!WIN,first };
        break
    od;
    do
    :: link9?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[9] = (first == 10); link10!WIN,first };
            break
        :: else -> link10!tag,first
        fi
    od;
    terminated[9] = true
}

proctype R11() {
    byte first, second;
    mtype tag;
    link11!ONE,11;
    do
    :: link10?ONE,first ->
        if
        :: first == 11 ->
            atomic { elected[10] = true; link11!WIN,first };
            break
        :: else ->
            link11!TWO,first;
            link10?TWO,second;
            if
            :: first > 11 && second < first ->
                link11!ONE,first;
                if
                :: first == N -> link10?ONE,N; link11!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link10?WIN,first ->
        atomic { elected[10] = (first == 11); link11!WIN,first };
        break
    od;
    do
    :: link10?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[10] = (first == 11); link11!WIN,first };
            break
        :: else -> link11!tag,first
        fi
    od;
    terminated[10] = true
}

proctype R12() {
    byte first, second;
    mtype tag;
    link12!ONE,12;
    do
    :: link11?ONE,first ->
        if
        :: first == 12 ->
            atomic { elected[11] = true; link12!WIN,first };
            break
        :: else ->
            link12!TWO,first;
            link11?TWO,second;
            if
            :: first > 12 && second < first ->
                link12!ONE,first;
                if
                :: first == N -> link11?ONE,N; link12!WIN,N; break
                :: else -> skip
                fi
            :: else -> break
            fi
        fi
    :: link11?WIN,first ->
        atomic { elected[11] = (first == 12); link12!WIN,first };
        break
    od;
    do
    :: link11?tag,first ->
        if
        :: tag == WIN ->
            atomic { elected[11] = (first == 12); link12!WIN,first };
            break
        :: else -> link12!tag,first
        fi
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

ltl SingleLeader { [] (elected[0] + elected[1] + elected[2] + elected[3] + elected[4] + elected[5] + elected[6] + elected[7] + elected[8] + elected[9] + elected[10] + elected[11] <= 1) }
ltl LeaderElected { <> SOME_ELECTED }
ltl MaxIdIsLeader { <> elected[11] }
ltl ProtocolFinishes { <> ALL_DONE }
