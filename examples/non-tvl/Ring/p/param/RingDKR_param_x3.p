type tConfig = (next: machine, rank: int);
event eConfigure: tConfig;

event eOne: int;
event eTwo: int;
event eWin: int;

type tLabelPosition = (rank: int, entered: bool);
event eContinue;
event eMe: tLabelPosition;
event eActorEnd: int;

// Keep the TVL label observable while other participants can take a step
fun VisitMe(node: machine, rank: int) {
    announce eMe, (rank = rank, entered = true);
    send node, eContinue;
    receive { case eContinue: {} }
    announce eMe, (rank = rank, entered = false);
}

machine Participant {
    var next: machine;
    var first: int;
    var rank: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: tConfig) {
            next = input.next;
            rank = input.rank;
            send next, eOne, rank;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == rank) {
                send next, eWin, candidate;
                goto Relay;
            }
            first = candidate;
            send next, eTwo, first;
            goto AwaitSecond;
        }
        on eWin do (winner: int) {
            send next, eWin, winner;
            goto Relay;
        }
    }

    state AwaitSecond {
        defer eOne, eWin;
        on eTwo do (second: int) {
            if (first > rank && second < first) {
                send next, eOne, first;
                if (first == 12) {
                    goto AwaitMaximum;
                }
                goto Active;
            }
            goto Relay;
        }
    }

    state AwaitMaximum {
        defer eTwo, eWin;
        on eOne do (candidate: int) {
            if (candidate == 12) {
                send next, eWin, 12;
                goto Relay;
            }
        }
    }

    state Relay {
        on eOne do (candidate: int) {
            send next, eOne, candidate;
        }
        on eTwo do (candidate: int) {
            send next, eTwo, candidate;
        }
        on eWin do (winner: int) {
            if (winner == rank) { VisitMe(this, rank); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, rank; }
        ignore eOne, eTwo, eWin;
    }
}

machine Main {
    var r1: machine;
    var r2: machine;
    var r3: machine;
    var r4: machine;
    var r5: machine;
    var r6: machine;
    var r7: machine;
    var r8: machine;
    var r9: machine;
    var r10: machine;
    var r11: machine;
    var r12: machine;

    start state Init {
        entry {
            r1 = new Participant();
            r2 = new Participant();
            r3 = new Participant();
            r4 = new Participant();
            r5 = new Participant();
            r6 = new Participant();
            r7 = new Participant();
            r8 = new Participant();
            r9 = new Participant();
            r10 = new Participant();
            r11 = new Participant();
            r12 = new Participant();
            send r1, eConfigure, (next = r2, rank = 1);
            send r2, eConfigure, (next = r3, rank = 2);
            send r3, eConfigure, (next = r4, rank = 3);
            send r4, eConfigure, (next = r5, rank = 4);
            send r5, eConfigure, (next = r6, rank = 5);
            send r6, eConfigure, (next = r7, rank = 6);
            send r7, eConfigure, (next = r8, rank = 7);
            send r8, eConfigure, (next = r9, rank = 8);
            send r9, eConfigure, (next = r10, rank = 9);
            send r10, eConfigure, (next = r11, rank = 10);
            send r11, eConfigure, (next = r12, rank = 11);
            send r12, eConfigure, (next = r1, rank = 12);
        }
    }
}

spec SingleLeader observes eMe {
    var atMe: bool;

    start state Watching {
        on eMe do (p: tLabelPosition) {
            if (p.entered) {
                assert !atMe, "Two participants are at me simultaneously";
            }
            atMe = p.entered;
        }
    }
}

spec LeaderElected observes eMe {
    start hot state Electing {
        on eMe do (p: tLabelPosition) {
            if (p.entered) { goto Elected; }
        }
    }
    cold state Elected { ignore eMe; }
}

spec MaxIdIsLeader observes eMe {
    start hot state Electing {
        on eMe do (p: tLabelPosition) {
            if (p.entered && p.rank == 12) { goto Elected; }
        }
    }
    cold state Elected { ignore eMe; }
}

spec ProtocolFinishes observes eActorEnd {
    var ended: set[int];

    fun Finish(rank: int) {
        ended += (rank);
        if (sizeof(ended) == 12) { goto Finished; }
    }

    start hot state Waiting {
        on eActorEnd do Finish;
    }
    cold state Finished { ignore eActorEnd; }
}

test tcRingDKR [main = Main]:
    assert SingleLeader, LeaderElected, MaxIdIsLeader, ProtocolFinishes in { Main, Participant };
