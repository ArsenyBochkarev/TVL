type tConfig = (next: machine, rank: int);
event eConfigure: tConfig;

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

machine Participant {
    var next: machine;
    var active: bool;
    var rank: int;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: tConfig) {
            next = input.next;
            rank = input.rank;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, rank);
                send next, eClaim, rank;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == rank) {
                if (active) { VisitLabel(this, eMe, rank); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > rank) {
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
        entry { announce eActorEnd, rank; }
        ignore eClaim, eStop;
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
            if (p.entered && p.rank == 12) { goto Electing; }
        }
    }
    hot state Electing {
        ignore eSnt;
        on eMe do (p: tLabelPosition) {
            if (p.entered && p.rank == 12) { goto Ready; }
        }
    }
}

spec ProtocolFinishes observes eSnt, eActorEnd {
    var ended: set[int];

    fun Finish(rank: int) {
        ended += (rank);
        if (sizeof(ended) == 12) { goto Finished; }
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

test tcRingLCR [main = Main]:
    assert SingleLeader, LeaderElected, MaxIdWins, ProtocolFinishes in { Main, Participant };
