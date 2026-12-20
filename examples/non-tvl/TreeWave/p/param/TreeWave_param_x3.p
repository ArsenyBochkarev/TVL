// A final send ends its actor in the same step that queues the token
type tToken = (sender: machine, finalSend: bool);
event eToken: tToken;
event eTokenReceived: bool;

machine Leaf {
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

machine Controller {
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

machine Relay {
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
            controller = new Controller();
            v4 = new Relay(controller);
            v6 = new Relay(controller);
            v3 = new Relay(v4);
            v7 = new Relay(v6);
            v2 = new Relay(v3);
            v8 = new Relay(v7);
            new Leaf(v2);
            new Leaf(v8);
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
    assert FinishingProperty, MsgDeliveredProperty, ValidityProperty in { Leaf, Controller, Relay, Main };
