// A final send ends its actor in the same step that queues the token
type tToken = (sender: machine, finalSend: bool);
event eToken: tToken;
event eTokenReceived: bool;

machine A {
    start state Waiting {
        entry (parent: machine) {
            send parent, eToken, (sender = this, finalSend = false);
        }
        on eToken do {
            announce eTokenReceived, true;
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine C {
    start state Waiting {
        entry (parent: machine) {
            send parent, eToken, (sender = this, finalSend = false);
        }
        on eToken do {
            announce eTokenReceived, true;
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine B {
    var first: machine;
    var received: int;
    start state Waiting {
        on eToken do (token: tToken) {
            announce eTokenReceived, false;
            received = received + 1;
            if (received == 1) {
                first = token.sender;
            } else {
                send first, eToken, (sender = this, finalSend = false);
                send token.sender, eToken, (sender = this, finalSend = true);
                goto Done;
            }
        }
    }

    state Done {
        defer eToken;
    }
}

machine V2 {
    var parent: machine;
    var child: machine;
    start state Collect {
        entry (up: machine) { parent = up; }
        on eToken do (token: tToken) {
            announce eTokenReceived, false;
            child = token.sender;
            send parent, eToken, (sender = this, finalSend = false);
            goto Reply;
        }
    }

    state Reply {
        on eToken do {
            announce eTokenReceived, false;
            send child, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine V3 {
    var parent: machine;
    var child: machine;
    start state Collect {
        entry (up: machine) { parent = up; }
        on eToken do (token: tToken) {
            announce eTokenReceived, false;
            child = token.sender;
            send parent, eToken, (sender = this, finalSend = false);
            goto Reply;
        }
    }

    state Reply {
        on eToken do {
            announce eTokenReceived, false;
            send child, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine V4 {
    var parent: machine;
    var child: machine;
    start state Collect {
        entry (up: machine) { parent = up; }
        on eToken do (token: tToken) {
            announce eTokenReceived, false;
            child = token.sender;
            send parent, eToken, (sender = this, finalSend = false);
            goto Reply;
        }
    }

    state Reply {
        on eToken do {
            announce eTokenReceived, false;
            send child, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine V6 {
    var parent: machine;
    var child: machine;
    start state Collect {
        entry (up: machine) { parent = up; }
        on eToken do (token: tToken) {
            announce eTokenReceived, false;
            child = token.sender;
            send parent, eToken, (sender = this, finalSend = false);
            goto Reply;
        }
    }

    state Reply {
        on eToken do {
            announce eTokenReceived, false;
            send child, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine V7 {
    var parent: machine;
    var child: machine;
    start state Collect {
        entry (up: machine) { parent = up; }
        on eToken do (token: tToken) {
            announce eTokenReceived, false;
            child = token.sender;
            send parent, eToken, (sender = this, finalSend = false);
            goto Reply;
        }
    }

    state Reply {
        on eToken do {
            announce eTokenReceived, false;
            send child, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine V8 {
    var parent: machine;
    var child: machine;
    start state Collect {
        entry (up: machine) { parent = up; }
        on eToken do (token: tToken) {
            announce eTokenReceived, false;
            child = token.sender;
            send parent, eToken, (sender = this, finalSend = false);
            goto Reply;
        }
    }

    state Reply {
        on eToken do {
            announce eTokenReceived, false;
            send child, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine Main {
    start state Init {
        entry {
            var controller: machine;
            var v2: machine;
            var v3: machine;
            var v4: machine;
            var v6: machine;
            var v7: machine;
            var v8: machine;
            controller = new B();
            v4 = new V4(controller);
            v6 = new V6(controller);
            v3 = new V3(v4);
            v7 = new V7(v6);
            v2 = new V2(v3);
            v8 = new V8(v7);
            new A(v2);
            new C(v8);
        }
    }
}

spec FinishingProperty observes eToken, eTokenReceived {
    var finished: int;

    start hot state Running {
        on eToken do (token: tToken) {
            if (token.finalSend) { RecordEnd(); }
        }
        on eTokenReceived do (finalReceive: bool) {
            if (finalReceive) { RecordEnd(); }
        }
    }

    fun RecordEnd() {
        finished = finished + 1;
        if (finished == 9) { goto Done; }
    }

    cold state Done {}
}

// The wave sends at most one token per directed edge, so every copy is
// eventually received exactly when the number outstanding eventually returns to zero
spec MsgDeliveredProperty observes eToken, eTokenReceived {
    var pending: int;

    start cold state Empty {
        on eToken do {
            pending = 1;
            goto InTransit;
        }
    }

    hot state InTransit {
        on eToken do { pending = pending + 1; }
        on eTokenReceived do {
            pending = pending - 1;
            if (pending == 0) { goto Empty; }
        }
    }
}

spec ValidityProperty observes eToken, eTokenReceived {
    var pending: int;
    var finished: int;

    start state Checking {
        on eToken do (token: tToken) { RecordStep(1, token.finalSend); }
        on eTokenReceived do (finalReceive: bool) { RecordStep(-1, finalReceive); }
    }

    fun RecordStep(change: int, actorEnds: bool) {
        pending = pending + change;
        if (actorEnds) { finished = finished + 1; }
        assert finished < 9 || pending == 0, "Tokens remain queued at termination";
    }
}

test tcTreeWave [main = Main]:
    assert FinishingProperty, MsgDeliveredProperty, ValidityProperty in { A, C, B, V2, V3, V4, V6, V7, V8, Main };
