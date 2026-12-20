event eConfigure: machine;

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

machine R1 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 1;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 1) {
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
            if (first > 1 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 1) { VisitMe(this, 1); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 1; }
        ignore eOne, eTwo, eWin;
    }
}

machine R2 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 2;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 2) {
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
            if (first > 2 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 2) { VisitMe(this, 2); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 2; }
        ignore eOne, eTwo, eWin;
    }
}

machine R3 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 3;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 3) {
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
            if (first > 3 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 3) { VisitMe(this, 3); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 3; }
        ignore eOne, eTwo, eWin;
    }
}

machine R4 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 4;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 4) {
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
            if (first > 4 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 4) { VisitMe(this, 4); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 4; }
        ignore eOne, eTwo, eWin;
    }
}

machine R5 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 5;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 5) {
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
            if (first > 5 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 5) { VisitMe(this, 5); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 5; }
        ignore eOne, eTwo, eWin;
    }
}

machine R6 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 6;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 6) {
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
            if (first > 6 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 6) { VisitMe(this, 6); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 6; }
        ignore eOne, eTwo, eWin;
    }
}

machine R7 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 7;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 7) {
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
            if (first > 7 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 7) { VisitMe(this, 7); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 7; }
        ignore eOne, eTwo, eWin;
    }
}

machine R8 {
    var next: machine;
    var first: int;

    start state Init {
        defer eOne, eTwo, eWin;
        on eConfigure do (input: machine) {
            next = input;
            send next, eOne, 8;
            goto Active;
        }
    }

    state Active {
        defer eTwo;
        on eOne do (candidate: int) {
            if (candidate == 8) {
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
            if (first > 8 && second < first) {
                send next, eOne, first;
                if (first == 8) {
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
            if (candidate == 8) {
                send next, eWin, 8;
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
            if (winner == 8) { VisitMe(this, 8); }
            send next, eWin, winner;
            goto Done;
        }
    }

    state Done {
        entry { announce eActorEnd, 8; }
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

    start state Init {
        entry {
            r1 = new R1();
            r2 = new R2();
            r3 = new R3();
            r4 = new R4();
            r5 = new R5();
            r6 = new R6();
            r7 = new R7();
            r8 = new R8();
            send r1, eConfigure, r2;
            send r2, eConfigure, r3;
            send r3, eConfigure, r4;
            send r4, eConfigure, r5;
            send r5, eConfigure, r6;
            send r6, eConfigure, r7;
            send r7, eConfigure, r8;
            send r8, eConfigure, r1;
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
            if (p.entered && p.rank == 8) { goto Elected; }
        }
    }
    cold state Elected { ignore eMe; }
}

spec ProtocolFinishes observes eActorEnd {
    var ended: set[int];

    fun Finish(rank: int) {
        ended += (rank);
        if (sizeof(ended) == 8) { goto Finished; }
    }

    start hot state Waiting {
        on eActorEnd do Finish;
    }
    cold state Finished { ignore eActorEnd; }
}

test tcRingDKR [main = Main]:
    assert SingleLeader, LeaderElected, MaxIdIsLeader, ProtocolFinishes in { Main, R1, R2, R3, R4, R5, R6, R7, R8 };
