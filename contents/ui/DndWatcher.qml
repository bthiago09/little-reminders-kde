import QtQuick
import org.kde.plasma.workspace.dbus as DBus

// Tells whether Plasma is holding back notifications (Do Not Disturb),
// either because the user asked or by itself, e.g. over fullscreen apps.
QtObject {
    id: watcher

    readonly property bool active: server.properties.Inhibited === true

    readonly property DBus.Properties server: DBus.Properties {
        busType: DBus.BusType.Session
        service: "org.freedesktop.Notifications"
        path: "/org/freedesktop/Notifications"
        iface: "org.freedesktop.Notifications"
    }
}
