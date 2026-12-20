event eConfigure: seq[machine];
event eInit;
event eEcho;
event eSnt;
event eNoInit;
event eNodeEnded;

machine N1 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;

            if (choose()) {
                announce eSnt;
                Broadcast(eInit);
                Broadcast(eEcho);
            } else {
                announce eNoInit;
            }
            goto Waiting;
        }
    }

    state Waiting {
        ignore eInit;
        on eEcho do {
            received = received + 1;
            if (received == 2) {
                goto Done;
            }
        }
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }
}

machine N2 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N3 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N4 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N5 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N6 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N7 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N8 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N9 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N10 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N11 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine N12 {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        on eEcho do CountEcho;
    }

    state Fallback {
        on eInit do CountFallback;
        on eEcho do CountFallback;
    }

    state Done {
        entry { announce eNodeEnded; }
        ignore eInit, eEcho;
    }

    fun Broadcast(kind: event) {
        var peer: machine;
        foreach (peer in peers) {
            if (peer != this) {
                send peer, kind;
            }
        }
    }

    fun CountEcho() {
        received = received + 1;
        if (received == 2) {
            goto Done;
        }
    }

    fun CountFallback() {
        received = received + 1;
        if (received == 2) {
            Broadcast(eEcho);
            goto Done;
        }
    }
}

machine Main {
    var peers: seq[machine];
    var n1: machine;
    var n2: machine;
    var n3: machine;
    var n4: machine;
    var n5: machine;
    var n6: machine;
    var n7: machine;
    var n8: machine;
    var n9: machine;
    var n10: machine;
    var n11: machine;
    var n12: machine;

    start state Init {
        entry {
            n1 = new N1();
            n2 = new N2();
            n3 = new N3();
            n4 = new N4();
            n5 = new N5();
            n6 = new N6();
            n7 = new N7();
            n8 = new N8();
            n9 = new N9();
            n10 = new N10();
            n11 = new N11();
            n12 = new N12();
            peers = default(seq[machine]);
            peers += (sizeof(peers), n1);
            peers += (sizeof(peers), n2);
            peers += (sizeof(peers), n3);
            peers += (sizeof(peers), n4);
            peers += (sizeof(peers), n5);
            peers += (sizeof(peers), n6);
            peers += (sizeof(peers), n7);
            peers += (sizeof(peers), n8);
            peers += (sizeof(peers), n9);
            peers += (sizeof(peers), n10);
            peers += (sizeof(peers), n11);
            peers += (sizeof(peers), n12);
            send n2, eConfigure, peers;
            send n3, eConfigure, peers;
            send n4, eConfigure, peers;
            send n5, eConfigure, peers;
            send n6, eConfigure, peers;
            send n7, eConfigure, peers;
            send n8, eConfigure, peers;
            send n9, eConfigure, peers;
            send n10, eConfigure, peers;
            send n11, eConfigure, peers;
            send n12, eConfigure, peers;
            send n1, eConfigure, peers;
        }
    }
}

spec Relay observes eNodeEnded {
    var ended: int;

    start state NoneEnded {
        on eNodeEnded do {
            ended = 1;
            goto WaitingForAll;
        }
    }

    hot state WaitingForAll {
        on eNodeEnded do {
            ended = ended + 1;
            if (ended == 12) {
                goto AllEnded;
            }
        }
    }

    cold state AllEnded {}
}

spec Correctness observes eSnt, eNodeEnded {
    var ended: int;

    start state WaitingForSnt {
        on eSnt goto WaitingForAll;
        on eNodeEnded do CountEnd;
    }

    hot state WaitingForAll {
        on eNodeEnded do CountEnd;
    }

    cold state AllEnded {
        ignore eSnt;
    }

    fun CountEnd() {
        ended = ended + 1;
        if (ended == 12) {
            goto AllEnded;
        }
    }
}

spec Unforgeability observes eNoInit, eNodeEnded {
    var noInit: bool;
    var anyEnded: bool;

    start state Watching {
        on eNoInit do {
            noInit = true;
            assert !anyEnded, "A node had already ended when the sender reached n_init";
        }
        on eNodeEnded do {
            anyEnded = true;
            assert !noInit, "A node ended after the sender reached n_init";
        }
    }
}

module Nodes = { Main, N1, N2, N3, N4, N5, N6, N7, N8, N9, N10, N11, N12 };

test tcReliableBroadcastOnePhase [main = Main]:
    assert Relay, Correctness, Unforgeability in Nodes;
