import QtQuick
import org.kde.plasma.workspace.dbus as DBus

// Tells whether the screen is locked. Plasma doesn't expose the time since
// the last input to widgets (GetSessionIdleTime is unsupported on Wayland),
// so a locked screen is how we know the user is away.
QtObject {
    id: watcher

    property bool locked: false

    // Overridable so tests can point it at a fake service.
    property string service: "org.freedesktop.ScreenSaver"

    // The signal only reports changes; this covers a widget that starts
    // while the screen is already locked.
    Component.onCompleted: DBus.SessionBus.asyncCall({
        service: watcher.service,
        path: "/ScreenSaver",
        iface: "org.freedesktop.ScreenSaver",
        member: "GetActive"
    }, reply => watcher.locked = !!reply.value, () => {})

    readonly property DBus.SignalWatcher signals: DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: watcher.service
        path: "/ScreenSaver"
        iface: "org.freedesktop.ScreenSaver"

        // The "dbus" prefix is how SignalWatcher maps to ActiveChanged(bool).
        function dbusActiveChanged(active) {
            watcher.locked = active;
        }
    }
}
