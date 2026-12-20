#ifndef K
#define K 20
#endif

mtype = { DeviceAdded, DeviceMounted };
chan udev_automount = [K] of { mtype };
chan automount_manager = [K] of { mtype };

active proctype UDev() {
    do
    :: true ->
detected:
        udev_automount!DeviceAdded
    :: true -> skip
    od
}

active proctype Automount() {
    do
    :: udev_automount?DeviceAdded ->
        if
        :: true ->
mount_ok:
            skip;
            automount_manager!DeviceMounted
        :: true ->
ignore_device:
            skip
        fi
    od
}

active proctype FileManager() {
    do
    :: automount_manager?DeviceMounted ->
gui_notify:
        skip
    od
}

ltl NotifyAfterMount { [] (Automount@mount_ok -> <> FileManager@gui_notify) }
