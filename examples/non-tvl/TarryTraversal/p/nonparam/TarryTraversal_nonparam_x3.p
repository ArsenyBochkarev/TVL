event eConfigure: seq[machine];
// A final send ends its actor in the same step that queues the token
type tToken = (sender: machine, finalSend: bool);
event eToken: tToken;
event eTokenReceived;
event eDecided;

machine A {
    var remaining: seq[machine];

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            remaining = input;
            goto Selecting;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            goto Selecting;
        }
    }

    state Selecting {
        entry {
            var chosen: int;
            var target: machine;
            if (sizeof(remaining) == 0) {
                announce eDecided;
                goto Done;
            }
            chosen = choose(sizeof(remaining));
            target = remaining[chosen];
            remaining -= chosen;
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state Done {
        defer eToken;
    }
}

machine B1 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine B2 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine B3 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine B4 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine B5 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine C {
    var remaining: seq[machine];
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            remaining = input;
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var i: int;
            announce eTokenReceived;
            parent = token.sender;
            while (i < sizeof(remaining)) {
                if (remaining[i] == parent) {
                    remaining -= i;
                    break;
                }
                i = i + 1;
            }
            goto Selecting;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            goto Selecting;
        }
    }

    state Selecting {
        entry {
            var chosen: int;
            var target: machine;
            if (sizeof(remaining) == 0) {
                send parent, eToken, (sender = this, finalSend = true);
                goto Done;
            }
            chosen = choose(sizeof(remaining));
            target = remaining[chosen];
            remaining -= chosen;
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state Done {
        defer eToken;
    }
}

machine D5 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine D4 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine D3 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine D2 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine D1 {
    var first: machine;
    var second: machine;
    var parent: machine;

    start state Init {
        defer eToken;
        on eConfigure do (input: seq[machine]) {
            first = input[0];
            second = input[1];
            goto AwaitParent;
        }
    }

    state AwaitParent {
        on eToken do (token: tToken) {
            var target: machine;
            announce eTokenReceived;
            parent = token.sender;
            if (parent == first) {
                target = second;
            } else {
                target = first;
            }
            send target, eToken, (sender = this, finalSend = false);
            goto AwaitReturn;
        }
    }

    state AwaitReturn {
        on eToken do {
            announce eTokenReceived;
            send parent, eToken, (sender = this, finalSend = true);
            goto Done;
        }
    }

    state Done {
        defer eToken;
    }
}

machine Main {
    var neighbors: seq[machine];
    var a: machine;
    var b1: machine;
    var b2: machine;
    var b3: machine;
    var b4: machine;
    var b5: machine;
    var c: machine;
    var d5: machine;
    var d4: machine;
    var d3: machine;
    var d2: machine;
    var d1: machine;

    start state Init {
        entry {
            a = new A();
            b1 = new B1();
            b2 = new B2();
            b3 = new B3();
            b4 = new B4();
            b5 = new B5();
            c = new C();
            d5 = new D5();
            d4 = new D4();
            d3 = new D3();
            d2 = new D2();
            d1 = new D1();
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), b1);
            neighbors += (sizeof(neighbors), c);
            neighbors += (sizeof(neighbors), d1);
            send a, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), a);
            neighbors += (sizeof(neighbors), b2);
            send b1, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), b1);
            neighbors += (sizeof(neighbors), b3);
            send b2, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), b2);
            neighbors += (sizeof(neighbors), b4);
            send b3, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), b3);
            neighbors += (sizeof(neighbors), b5);
            send b4, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), b4);
            neighbors += (sizeof(neighbors), c);
            send b5, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), a);
            neighbors += (sizeof(neighbors), b5);
            neighbors += (sizeof(neighbors), d5);
            send c, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), d4);
            neighbors += (sizeof(neighbors), c);
            send d5, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), d3);
            neighbors += (sizeof(neighbors), d5);
            send d4, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), d2);
            neighbors += (sizeof(neighbors), d4);
            send d3, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), d1);
            neighbors += (sizeof(neighbors), d3);
            send d2, eConfigure, neighbors;
            neighbors = default(seq[machine]);
            neighbors += (sizeof(neighbors), a);
            neighbors += (sizeof(neighbors), d2);
            send d1, eConfigure, neighbors;
        }
    }
}

spec FinishingProperty observes eToken, eDecided {
    var finished: int;

    start hot state Running {
        on eToken do (token: tToken) {
            if (token.finalSend) { RecordEnd(); }
        }
        on eDecided do { RecordEnd(); }
    }

    fun RecordEnd() {
        finished = finished + 1;
        if (finished == 12) { goto Done; }
    }

    cold state Done {}
}

// The traversal sends at most one token per directed edge, so every copy is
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

spec ValidityProperty observes eToken, eTokenReceived, eDecided {
    var pending: int;
    var finished: int;

    start state Checking {
        on eToken do (token: tToken) { RecordStep(1, token.finalSend); }
        on eTokenReceived do { RecordStep(-1, false); }
        on eDecided do { RecordStep(0, true); }
    }

    fun RecordStep(change: int, actorEnds: bool) {
        pending = pending + change;
        if (actorEnds) { finished = finished + 1; }
        assert finished < 12 || pending == 0, "Tokens remain queued at termination";
    }
}

spec Correctness observes eToken, eDecided {
    var finishedPeers: set[machine];

    start state Checking {
        on eToken do (token: tToken) {
            if (token.finalSend) { finishedPeers += (token.sender); }
        }
        on eDecided do {
            assert sizeof(finishedPeers) == 11, "The initiator ended before all peers";
        }
    }
}

test tcTarryTraversal [main = Main]:
    assert FinishingProperty, MsgDeliveredProperty, ValidityProperty, Correctness in { A, B1, B2, B3, B4, B5, C, D5, D4, D3, D2, D1, Main };
