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
                if (first == 4) {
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
            if (candidate == 4) {
                send next, eWin, 4;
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
                if (first == 4) {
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
            if (candidate == 4) {
                send next, eWin, 4;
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
                if (first == 4) {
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
            if (candidate == 4) {
                send next, eWin, 4;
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
                if (first == 4) {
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
            if (candidate == 4) {
                send next, eWin, 4;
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

machine Main {
    var r1: machine;
    var r2: machine;
    var r3: machine;
    var r4: machine;

    start state Init {
        entry {
            r1 = new R1();
            r2 = new R2();
            r3 = new R3();
            r4 = new R4();
            send r1, eConfigure, r2;
            send r2, eConfigure, r3;
            send r3, eConfigure, r4;
            send r4, eConfigure, r1;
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
            if (p.entered && p.rank == 4) { goto Elected; }
        }
    }
    cold state Elected { ignore eMe; }
}

spec ProtocolFinishes observes eActorEnd {
    var ended: set[int];

    fun Finish(rank: int) {
        ended += (rank);
        if (sizeof(ended) == 4) { goto Finished; }
    }

    start hot state Waiting {
        on eActorEnd do Finish;
    }
    cold state Finished { ignore eActorEnd; }
}

test tcRingDKR [main = Main]:
    assert SingleLeader, LeaderElected, MaxIdIsLeader, ProtocolFinishes in { Main, R1, R2, R3, R4 };
