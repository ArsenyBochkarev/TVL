---------------- MODULE USB_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == {"UDev", "Automount", "FileManager"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm USB_nonparam {
  variables q = [e \in Links |-> <<>>];

  macro Send(who, dst, msg) {
    await Len(q[<<who, dst>>]) < K;
    q[<<who, dst>>] := Append(q[<<who, dst>>], msg);
  }

  macro Receive(who, src, msg) {
    await Len(q[<<src, who>>]) > 0;
    await Head(q[<<src, who>>]) = msg;
    q[<<src, who>>] := Tail(q[<<src, who>>]);
  }

  fair process (UDev \in {"UDev"}) {
  device_loop:
    while (TRUE) {
      either {
      detected:
        Send(self, "Automount", "DeviceAdded");
      } or {
      no_device:
        skip;
      };
    };
  }

  fair process (Automount \in {"Automount"}) {
  mount_loop:
    while (TRUE) {
      Receive(self, "UDev", "DeviceAdded");
    choose_mount:
      either {
      mount_ok:
        skip;
      send_notification:
        Send(self, "FileManager", "DeviceMounted");
      } or {
      ignore:
        skip;
      };
    };
  }

  fair process (FileManager \in {"FileManager"}) {
  notification_loop:
    while (TRUE) {
      Receive(self, "Automount", "DeviceMounted");
    gui_notify:
      skip;
    };
  }
} *)
\* BEGIN TRANSLATION (chksum(pcal) = "90439382" /\ chksum(tla) = "12fa548")
VARIABLES pc, q

vars == << pc, q >>

ProcSet == ({"UDev"}) \cup ({"Automount"}) \cup ({"FileManager"})

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        /\ pc = [self \in ProcSet |-> CASE self \in {"UDev"} -> "device_loop"
                                        [] self \in {"Automount"} -> "mount_loop"
                                        [] self \in {"FileManager"} -> "notification_loop"]

device_loop(self) == /\ pc[self] = "device_loop"
                     /\ \/ /\ pc' = [pc EXCEPT ![self] = "detected"]
                        \/ /\ pc' = [pc EXCEPT ![self] = "no_device"]
                     /\ q' = q

detected(self) == /\ pc[self] = "detected"
                  /\ Len(q[<<self, "Automount">>]) < K
                  /\ q' = [q EXCEPT ![<<self, "Automount">>] = Append(q[<<self, "Automount">>], "DeviceAdded")]
                  /\ pc' = [pc EXCEPT ![self] = "device_loop"]

no_device(self) == /\ pc[self] = "no_device"
                   /\ TRUE
                   /\ pc' = [pc EXCEPT ![self] = "device_loop"]
                   /\ q' = q

UDev(self) == device_loop(self) \/ detected(self) \/ no_device(self)

mount_loop(self) == /\ pc[self] = "mount_loop"
                    /\ Len(q[<<"UDev", self>>]) > 0
                    /\ Head(q[<<"UDev", self>>]) = "DeviceAdded"
                    /\ q' = [q EXCEPT ![<<"UDev", self>>] = Tail(q[<<"UDev", self>>])]
                    /\ pc' = [pc EXCEPT ![self] = "choose_mount"]

choose_mount(self) == /\ pc[self] = "choose_mount"
                      /\ \/ /\ pc' = [pc EXCEPT ![self] = "mount_ok"]
                         \/ /\ pc' = [pc EXCEPT ![self] = "ignore"]
                      /\ q' = q

mount_ok(self) == /\ pc[self] = "mount_ok"
                  /\ TRUE
                  /\ pc' = [pc EXCEPT ![self] = "send_notification"]
                  /\ q' = q

send_notification(self) == /\ pc[self] = "send_notification"
                           /\ Len(q[<<self, "FileManager">>]) < K
                           /\ q' = [q EXCEPT ![<<self, "FileManager">>] = Append(q[<<self, "FileManager">>], "DeviceMounted")]
                           /\ pc' = [pc EXCEPT ![self] = "mount_loop"]

ignore(self) == /\ pc[self] = "ignore"
                /\ TRUE
                /\ pc' = [pc EXCEPT ![self] = "mount_loop"]
                /\ q' = q

Automount(self) == mount_loop(self) \/ choose_mount(self) \/ mount_ok(self)
                      \/ send_notification(self) \/ ignore(self)

notification_loop(self) == /\ pc[self] = "notification_loop"
                           /\ Len(q[<<"Automount", self>>]) > 0
                           /\ Head(q[<<"Automount", self>>]) = "DeviceMounted"
                           /\ q' = [q EXCEPT ![<<"Automount", self>>] = Tail(q[<<"Automount", self>>])]
                           /\ pc' = [pc EXCEPT ![self] = "gui_notify"]

gui_notify(self) == /\ pc[self] = "gui_notify"
                    /\ TRUE
                    /\ pc' = [pc EXCEPT ![self] = "notification_loop"]
                    /\ q' = q

FileManager(self) == notification_loop(self) \/ gui_notify(self)

Next == (\E self \in {"UDev"}: UDev(self))
           \/ (\E self \in {"Automount"}: Automount(self))
           \/ (\E self \in {"FileManager"}: FileManager(self))

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in {"UDev"} : WF_vars(UDev(self))
        /\ \A self \in {"Automount"} : WF_vars(Automount(self))
        /\ \A self \in {"FileManager"} : WF_vars(FileManager(self))

\* END TRANSLATION 

NotifyAfterMount == (pc["Automount"] = "mount_ok") ~> (pc["FileManager"] = "gui_notify")
=============================================================================
