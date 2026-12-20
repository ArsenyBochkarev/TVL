type tPayment = (client: machine, watched: bool);
event eConfigure: machine;
event ePay: tPayment;
event eAck: tPayment;
event eProcessed: tPayment;
event eLost: tPayment;
event eClientLost: tPayment;
event eClientProcessed: tPayment;
event eTryAgain: tPayment;
event eThanks: tPayment;

event eMessageSelected;
event eSelectedMessageReceived;
event eFirstClient: machine;
event eLossDetected: machine;

// One sender may mark one outgoing message, including any copy sent on a retry
fun SendPayment(mayWatch: bool, target: machine, kind: event, client: machine): bool {
    var watched: bool;
    if (mayWatch) {
        watched = $;
    }
    if (watched) {
        announce eMessageSelected;
    }
    send target, kind, (client = client, watched = watched);
    return mayWatch && !watched;
}

fun RecordDelivery(msg: tPayment) {
    if (msg.watched) {
        announce eSelectedMessageReceived;
    }
}

machine Client1 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client2 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client3 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client4 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client5 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client6 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client7 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client8 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client9 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client10 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client11 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Client12 {
    var gateway: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            gateway = input;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
            goto AwaitAck;
        }
    }

    state AwaitAck {
        on eAck do (msg: tPayment) {
            RecordDelivery(msg);
            goto AwaitResult;
        }
    }

    state AwaitResult {
        on eAck do (msg: tPayment) { RecordDelivery(msg); }
        on eLost do (msg: tPayment) {
            RecordDelivery(msg);
            announce eLossDetected, this;
            mayWatch = SendPayment(mayWatch, gateway, ePay, this);
        }
        on eProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, gateway, eThanks, this);
            goto Done;
        }
    }

    state Done {}
}

machine Gateway {
    var broker: machine;
    var thanks: int;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            broker = input;
            goto Running;
        }
    }

    // All clients share this machine's event queue
    state Running {
        on ePay do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, broker, ePay, msg.client);
        }
        on eThanks do (msg: tPayment) {
            RecordDelivery(msg);
            thanks = thanks + 1;
            if (thanks == 12) {
                mayWatch = SendPayment(mayWatch, broker, eThanks, default(machine));
                goto Done;
            }
        }
    }

    state Done {}
}

machine Broker {
    var processor: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            processor = input;
            goto Running;
        }
    }

    state Running {
        on ePay do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, processor, ePay, msg.client);
            mayWatch = SendPayment(mayWatch, msg.client, eAck, msg.client);
        }
        on eClientLost do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, msg.client, eLost, msg.client);
        }
        on eClientProcessed do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, msg.client, eProcessed, msg.client);
        }
        on eTryAgain do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, processor, ePay, msg.client);
        }
        on eThanks do (msg: tPayment) {
            RecordDelivery(msg);
            mayWatch = SendPayment(mayWatch, processor, eThanks, default(machine));
            goto Done;
        }
    }

    state Done {}
}

machine PayProcessor {
    var broker: machine;
    var mayWatch: bool;

    start state Init {
        entry (watch: bool) { mayWatch = watch; }
        on eConfigure do (input: machine) {
            broker = input;
            goto Running;
        }
    }

    state Running {
        on ePay do (msg: tPayment) {
            var outcome: int;
            RecordDelivery(msg);
            outcome = choose(3);
            if (outcome == 0) {
                mayWatch = SendPayment(mayWatch, broker, eClientLost, msg.client);
            } else if (outcome == 1) {
                mayWatch = SendPayment(mayWatch, broker, eTryAgain, msg.client);
            } else {
                mayWatch = SendPayment(mayWatch, broker, eClientProcessed, msg.client);
            }
        }
        on eThanks do (msg: tPayment) {
            RecordDelivery(msg);
            goto Done;
        }
    }

    state Done {}
}

machine Main {
    start state Init {
        entry {
            var c1: machine;
            var c2: machine;
            var c3: machine;
            var c4: machine;
            var c5: machine;
            var c6: machine;
            var c7: machine;
            var c8: machine;
            var c9: machine;
            var c10: machine;
            var c11: machine;
            var c12: machine;
            var gateway: machine;
            var broker: machine;
            var processor: machine;
            var sender: int;

            sender = choose(15);
            c1 = new Client1(sender == 0);
            c2 = new Client2(sender == 1);
            c3 = new Client3(sender == 2);
            c4 = new Client4(sender == 3);
            c5 = new Client5(sender == 4);
            c6 = new Client6(sender == 5);
            c7 = new Client7(sender == 6);
            c8 = new Client8(sender == 7);
            c9 = new Client9(sender == 8);
            c10 = new Client10(sender == 9);
            c11 = new Client11(sender == 10);
            c12 = new Client12(sender == 11);
            gateway = new Gateway(sender == 12);
            broker = new Broker(sender == 13);
            processor = new PayProcessor(sender == 14);
            announce eFirstClient, c1;
            send processor, eConfigure, broker;
            send broker, eConfigure, processor;
            send gateway, eConfigure, broker;
            send c1, eConfigure, gateway;
            send c2, eConfigure, gateway;
            send c3, eConfigure, gateway;
            send c4, eConfigure, gateway;
            send c5, eConfigure, gateway;
            send c6, eConfigure, gateway;
            send c7, eConfigure, gateway;
            send c8, eConfigure, gateway;
            send c9, eConfigure, gateway;
            send c10, eConfigure, gateway;
            send c11, eConfigure, gateway;
            send c12, eConfigure, gateway;
        }
    }
}

spec MsgDeliveredProperty observes eMessageSelected, eSelectedMessageReceived {
    start state Idle {
        on eMessageSelected goto Waiting;
    }
    hot state Waiting {
        on eSelectedMessageReceived goto Delivered;
    }
    cold state Delivered {}
}

spec LossDetectionProperty observes eFirstClient, eClientLost, eLossDetected {
    var first: machine;

    start state Init {
        on eFirstClient do (client: machine) {
            first = client;
            goto Ready;
        }
    }
    cold state Ready {
        ignore eLossDetected;
        on eClientLost do (msg: tPayment) {
            if (msg.client == first) {
                goto AwaitDetection;
            }
        }
    }
    hot state AwaitDetection {
        ignore eClientLost;
        on eLossDetected do (client: machine) {
            if (client == first) {
                goto Ready;
            }
        }
    }
}

test tcAMQP [main = Main]:
    assert MsgDeliveredProperty, LossDetectionProperty in { Main, Client1, Client2, Client3, Client4, Client5, Client6, Client7, Client8, Client9, Client10, Client11, Client12, Gateway, Broker, PayProcessor };
