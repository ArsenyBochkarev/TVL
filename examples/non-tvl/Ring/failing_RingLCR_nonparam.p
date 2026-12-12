event eConfigure: machine;

event eClaim: int;
event eStop;

type tLabelPosition = (rank: int, entered: bool);
event eContinue;
event eMe: tLabelPosition;
event eSnt: tLabelPosition;
event eActorEnd: int;

// Keep the TVL label observable while other participants can take a step
fun VisitLabel(node: machine, label: event, rank: int) {
    announce label, (rank = rank, entered = true);
    send node, eContinue;
    receive { case eContinue: {} }
    announce label, (rank = rank, entered = false);
}

machine R1 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 1);
                send next, eClaim, 1;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 1) {
                if (active) { VisitLabel(this, eMe, 1); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 1) {
                send next, eClaim, candidate;
            }
        }
        on eStop do {
            send next, eStop;
            goto Done;
        }
    }

    state AwaitStop {
        defer eClaim;
        on eStop goto Done;
    }

    state Done {
        entry { announce eActorEnd, 1; }
        ignore eClaim, eStop;
    }
}

machine R2 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 2);
                send next, eClaim, 2;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {
            if (candidate == 4) {
                return;
            }
            if (candidate == 2) {
                if (active) { VisitLabel(this, eMe, 2); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 2) {
                send next, eClaim, candidate;
            }
        }
        on eStop do {
            send next, eStop;
            goto Done;
        }
    }

    state AwaitStop {
        defer eClaim;
        on eStop goto Done;
    }

    state Done {
        entry { announce eActorEnd, 2; }
        ignore eClaim, eStop;
    }
}

machine R3 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 3);
                send next, eClaim, 3;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 3) {
                if (active) { VisitLabel(this, eMe, 3); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 3) {
                send next, eClaim, candidate;
            }
        }
        on eStop do {
            send next, eStop;
            goto Done;
        }
    }

    state AwaitStop {
        defer eClaim;
        on eStop goto Done;
    }

    state Done {
        entry { announce eActorEnd, 3; }
        ignore eClaim, eStop;
    }
}

machine R4 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 4);
                send next, eClaim, 4;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 4) {
                if (active) { VisitLabel(this, eMe, 4); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 4) {
                send next, eClaim, candidate;
            }
        }
        on eStop do {
            send next, eStop;
            goto Done;
        }
    }

    state AwaitStop {
        defer eClaim;
        on eStop goto Done;
    }

    state Done {
        entry { announce eActorEnd, 4; }
        ignore eClaim, eStop;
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

spec LeaderElected observes eSnt, eMe {
    var senders: int;
    var leaders: int;

    fun UpdateSenders(p: tLabelPosition) {
        if (p.entered) {
            senders = senders + 1;
            if (leaders == 0) { goto Electing; }
        } else {
            senders = senders - 1;
        }
    }

    fun UpdateLeaders(p: tLabelPosition) {
        if (p.entered) {
            leaders = leaders + 1;
            goto Ready;
        }
        leaders = leaders - 1;
        if (leaders == 0 && senders > 0) { goto Electing; }
    }

    start cold state Ready {
        on eSnt do UpdateSenders;
        on eMe do UpdateLeaders;
    }
    hot state Electing {
        on eSnt do UpdateSenders;
        on eMe do UpdateLeaders;
    }
}

spec MaxIdWins observes eSnt, eMe {
    start cold state Ready {
        ignore eMe;
        on eSnt do (p: tLabelPosition) {
            if (p.entered && p.rank == 4) { goto Electing; }
        }
    }
    hot state Electing {
        ignore eSnt;
        on eMe do (p: tLabelPosition) {
            if (p.entered && p.rank == 4) { goto Ready; }
        }
    }
}

spec ProtocolFinishes observes eSnt, eActorEnd {
    var ended: set[int];

    fun Finish(rank: int) {
        ended += (rank);
        if (sizeof(ended) == 4) { goto Finished; }
    }

    start cold state Ready {
        on eActorEnd do Finish;
        on eSnt do (p: tLabelPosition) {
            if (p.entered) { goto Waiting; }
        }
    }
    hot state Waiting {
        ignore eSnt;
        on eActorEnd do Finish;
    }
    cold state Finished { ignore eSnt, eActorEnd; }
}

module Ring = { Main, R1, R2, R3, R4 };
test tcSingleLeader [main = Main]: assert SingleLeader in Ring;
test tcLeaderElected [main = Main]: assert LeaderElected in Ring;
test tcMaxIdWins [main = Main]: assert MaxIdWins in Ring;
test tcProtocolFinishes [main = Main]: assert ProtocolFinishes in Ring;
