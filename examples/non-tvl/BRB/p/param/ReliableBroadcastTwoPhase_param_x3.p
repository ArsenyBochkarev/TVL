event eConfigure: seq[machine];
event eInit;
event eEcho;
event eVote;
event eSenderEnded;
event eReceiverEnded;

machine Initiator {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit, eVote;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            Broadcast(eInit);
            if (choose()) {
                goto AwaitEchoes;
            }
            goto Fallback;
        }
    }

    state AwaitEchoes {
        ignore eInit;
        defer eVote;
        on eEcho do {
            received = received + 1;
            if (received == 10) {
                Broadcast(eVote);
                received = 0;
                goto AwaitVotes;
            }
        }
    }

    state AwaitVotes {
        ignore eInit, eEcho;
        on eVote do {
            received = received + 1;
            if (received == 10) {
                goto Done;
            }
        }
    }

    state Fallback {
        ignore eInit, eEcho;
        on eVote do {

            if (received == 9) {
                Broadcast(eVote);
            } else {
                received = received + 1;
            }
        }
    }

    state Done {
        entry { announce eSenderEnded; }
        ignore eInit, eEcho, eVote;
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

machine Receiver {
    var peers: seq[machine];
    var received: int;

    start state Init {
        defer eEcho, eInit, eVote;
        on eConfigure do (input: seq[machine]) {
            peers = input;
            if (choose()) {
                goto AwaitInit;
            }
            goto Fallback;
        }
    }

    state AwaitInit {
        defer eEcho, eVote;
        on eInit do {
            Broadcast(eEcho);
            goto AwaitEchoes;
        }
    }
    state AwaitEchoes {
        ignore eInit;
        defer eVote;
        on eEcho do {
            received = received + 1;
            if (received == 10) {
                Broadcast(eVote);
                received = 0;
                goto AwaitVotes;
            }
        }
    }

    state AwaitVotes {
        ignore eInit, eEcho;
        on eVote do {
            received = received + 1;
            if (received == 10) {
                goto Done;
            }
        }
    }

    state Fallback {
        ignore eInit, eEcho;
        on eVote do {
            received = received + 1;
            if (received == 10) {
                Broadcast(eVote);
                goto Done;
            }
        }
    }

    state Done {
        entry { announce eReceiverEnded; }
        ignore eInit, eEcho, eVote;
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
            n1 = new Initiator();
            n2 = new Receiver();
            n3 = new Receiver();
            n4 = new Receiver();
            n5 = new Receiver();
            n6 = new Receiver();
            n7 = new Receiver();
            n8 = new Receiver();
            n9 = new Receiver();
            n10 = new Receiver();
            n11 = new Receiver();
            n12 = new Receiver();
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

spec Agreement observes eSenderEnded, eReceiverEnded {
    var receiversEnded: int;

    start state WaitingForSender {
        on eSenderEnded goto WaitingForReceivers;
        on eReceiverEnded do CountReceiver;
    }

    hot state WaitingForReceivers {
        on eReceiverEnded do CountReceiver;
    }

    cold state AllReceiversEnded {
        ignore eSenderEnded;
    }

    fun CountReceiver() {
        receiversEnded = receiversEnded + 1;
        if (receiversEnded == 11) {
            goto AllReceiversEnded;
        }
    }
}

module Nodes = { Main, Initiator, Receiver };

test tcAgreement [main = Main]: assert Agreement in Nodes;
