event eTick;
event eDeviceAdded: machine;
event eAddedConsumed;
event eDeviceMounted: machine;
event eMountedConsumed;
event eContinue;
event eMountOk: bool;
event eGuiNotify;
event eGuiNotifyDone;

fun ChannelCapacity(): int { return 20; }

machine UDev {
    var automount: machine;
    var free: int;
    var continuous: bool;

    start state Running {
        entry (input: (target: machine, capacity: int, continuous: bool)) {
            automount = input.target;
            free = input.capacity;
            continuous = input.continuous;
            send this, eTick;
        }
        on eAddedConsumed do { free = free + 1; }
        on eTick do {
            if (choose()) {
                if (free == 0) {
                    receive { case eAddedConsumed: {} }
                } else {
                    free = free - 1;
                }
                send automount, eDeviceAdded, this;
            }
            if (continuous) { send this, eTick; }
        }
    }
}

machine Automount {
    var fileManager: machine;
    var free: int;

    start state Init {
        entry (input: (target: machine, capacity: int, backlog: int)) {
            var queued: int;
            fileManager = input.target;
            free = input.capacity - input.backlog;
            queued = input.backlog;
            while (queued > 0) {
                send fileManager, eDeviceMounted, this;
                queued = queued - 1;
            }
            goto Running;
        }
    }

    state Running {
        on eMountedConsumed do { free = free + 1; }
        on eDeviceAdded do (source: machine) {
            send source, eAddedConsumed;
            if (choose()) { goto MountOk; }
        }
    }

    state MountOk {
        entry {
            announce eMountOk, true;
            send this, eContinue;
        }
        defer eDeviceAdded;
        on eMountedConsumed do { free = free + 1; }
        on eContinue do {
            announce eMountOk, false;
            if (free == 0) {
                receive { case eMountedConsumed: {} }
            } else {
                free = free - 1;
            }
            send fileManager, eDeviceMounted, this;
            goto Running;
        }
    }
}

machine FileManager {
    start state Running {
        on eDeviceMounted do (source: machine) {
            send source, eMountedConsumed;
            goto GuiNotify;
        }
    }

    state GuiNotify {
        entry {
            announce eGuiNotify;
            send this, eContinue;
        }
        defer eDeviceMounted;
        on eContinue do {
            announce eGuiNotifyDone;
            goto Running;
        }
    }
}

fun StartUSB(capacity: int, backlog: int, continuous: bool) {
    var manager: machine;
    var automount: machine;
    manager = new FileManager();
    automount = new Automount((target = manager, capacity = capacity, backlog = backlog));
    new UDev((target = automount, capacity = capacity, continuous = continuous));
}

machine Main {
    start state Init {
        entry { StartUSB(ChannelCapacity(), 0, true); }
    }
}

// Check the response to an arbitrary mount in the continuous service
// Earlier mounts can leave 0..K notifications queued or one in progress
// A notification already in progress satisfies the current obligation; on exit,
// the monitor checks again if mount_ok is still active
// Later device arrivals cannot overtake the selected mount or its notification
machine CheckMount {
    start state Init {
        entry {
            var backlog: int;
            var capacity: int;
            capacity = ChannelCapacity();
            while (backlog < capacity && choose()) {
                backlog = backlog + 1;
            }
            StartUSB(capacity, backlog, false);
        }
    }
}

spec NotifyAfterMount observes eMountOk, eGuiNotify, eGuiNotifyDone {
    var atMountOk: bool;

    start cold state Idle {
        on eMountOk do (entered: bool) {
            atMountOk = entered;
            if (entered) { goto AwaitNotification; }
        }
        on eGuiNotify goto Notifying;
    }

    hot state AwaitNotification {
        on eMountOk do TrackMount;
        on eGuiNotify goto Notifying;
    }

    cold state Notifying {
        on eMountOk do TrackMount;
        on eGuiNotifyDone do {
            if (atMountOk) { goto AwaitNotification; }
            goto Idle;
        }
    }

    fun TrackMount(entered: bool) {
        atMountOk = entered;
    }
}

test tcUSB [main = CheckMount]:
    assert NotifyAfterMount in { CheckMount, UDev, Automount, FileManager };
