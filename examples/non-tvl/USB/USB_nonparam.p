event eTick;
event eDeviceAdded;
event eDeviceMounted;
event eContinue;
event eMountOk: bool;
event eGuiNotify;
event eGuiNotifyDone;

machine UDev {
    var automount: machine;

    start state Running {
        entry (target: machine) {
            automount = target;
            send this, eTick;
        }
        on eTick do {
            if (choose()) {
                send automount, eDeviceAdded;
            }
            send this, eTick;
        }
    }
}

machine Automount {
    var fileManager: machine;

    start state Init {
        entry (target: machine) {
            fileManager = target;
            goto Running;
        }
    }

    state Running {
        on eDeviceAdded do {
            if (choose()) {
                goto MountOk;
            }
        }
    }

    state MountOk {
        entry {
            announce eMountOk, true;
            send this, eContinue;
        }
        defer eDeviceAdded;
        on eContinue do {
            announce eMountOk, false;
            send fileManager, eDeviceMounted;
            goto Running;
        }
    }
}

machine FileManager {
    start state Running {
        on eDeviceMounted goto GuiNotify;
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

machine Main {
    start state Init {
        entry {
            var manager: machine;
            var automount: machine;
            manager = new FileManager();
            automount = new Automount(manager);
            new UDev(automount);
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

test tcUSB [main = Main]:
    assert NotifyAfterMount in { Main, UDev, Automount, FileManager };
