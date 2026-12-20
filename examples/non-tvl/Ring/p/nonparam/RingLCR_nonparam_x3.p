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

machine R5 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 5);
                send next, eClaim, 5;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 5) {
                if (active) { VisitLabel(this, eMe, 5); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 5) {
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
        entry { announce eActorEnd, 5; }
        ignore eClaim, eStop;
    }
}

machine R6 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 6);
                send next, eClaim, 6;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 6) {
                if (active) { VisitLabel(this, eMe, 6); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 6) {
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
        entry { announce eActorEnd, 6; }
        ignore eClaim, eStop;
    }
}

machine R7 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 7);
                send next, eClaim, 7;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 7) {
                if (active) { VisitLabel(this, eMe, 7); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 7) {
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
        entry { announce eActorEnd, 7; }
        ignore eClaim, eStop;
    }
}

machine R8 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 8);
                send next, eClaim, 8;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 8) {
                if (active) { VisitLabel(this, eMe, 8); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 8) {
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
        entry { announce eActorEnd, 8; }
        ignore eClaim, eStop;
    }
}

machine R9 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 9);
                send next, eClaim, 9;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 9) {
                if (active) { VisitLabel(this, eMe, 9); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 9) {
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
        entry { announce eActorEnd, 9; }
        ignore eClaim, eStop;
    }
}

machine R10 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 10);
                send next, eClaim, 10;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 10) {
                if (active) { VisitLabel(this, eMe, 10); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 10) {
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
        entry { announce eActorEnd, 10; }
        ignore eClaim, eStop;
    }
}

machine R11 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 11);
                send next, eClaim, 11;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 11) {
                if (active) { VisitLabel(this, eMe, 11); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 11) {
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
        entry { announce eActorEnd, 11; }
        ignore eClaim, eStop;
    }
}

machine R12 {
    var next: machine;
    var active: bool;

    start state Init {
        defer eClaim, eStop;
        on eConfigure do (input: machine) {
            next = input;
            active = choose();
            if (active) {
                VisitLabel(this, eSnt, 12);
                send next, eClaim, 12;
            }
            goto Running;
        }
    }

    state Running {
        on eClaim do (candidate: int) {

            if (candidate == 12) {
                if (active) { VisitLabel(this, eMe, 12); }
                send next, eStop;
                goto AwaitStop;
            }
            if (!active || candidate > 12) {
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
        entry { announce eActorEnd, 12; }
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
            r1 = new R1();
            r2 = new R2();
            r3 = new R3();
            r4 = new R4();
            r5 = new R5();
            r6 = new R6();
            r7 = new R7();
            r8 = new R8();
            r9 = new R9();
            r10 = new R10();
            r11 = new R11();
            r12 = new R12();
            send r1, eConfigure, r2;
            send r2, eConfigure, r3;
            send r3, eConfigure, r4;
            send r4, eConfigure, r5;
            send r5, eConfigure, r6;
            send r6, eConfigure, r7;
            send r7, eConfigure, r8;
            send r8, eConfigure, r9;
            send r9, eConfigure, r10;
            send r10, eConfigure, r11;
            send r11, eConfigure, r12;
            send r12, eConfigure, r1;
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
    assert SingleLeader, LeaderElected, MaxIdWins, ProtocolFinishes in { Main, R1, R2, R3, R4, R5, R6, R7, R8, R9, R10, R11, R12 };
