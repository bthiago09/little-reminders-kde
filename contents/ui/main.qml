import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.notification
import "strings.js" as Strings

PlasmoidItem {
    id: root

    // Wall-clock "now", refreshed every tick. Remaining time is always
    // derived from it instead of counting down, so suspend can't skew it.
    property real now: Date.now()
    property real lastTick: Date.now()

    readonly property var cfg: Plasmoid.configuration
    readonly property string lang: Strings.resolve(cfg.language)

    function tr(key, arg) {
        return Strings.tr(lang, key, arg);
    }

    // ---- Reminder model ------------------------------------------------

    component Reminder: QtObject {
        // Prefix of the persisted config entry: `<key>State`.
        property string key
        // strings.js keys for the tooltip title and notification title.
        property string titleKey
        property string notifyKey
        property int intervalMin: 45

        // Moment it fires, in ms since epoch.
        property real dueAt: 0
        property bool paused: false
        // Time left (ms) frozen at the moment it was paused.
        property real pausedRemaining: 0
        // Already notified this cycle; prevents a notification every tick.
        property bool notified: false
        // The open Notification object, if any, so a reset can close it.
        property var notification: null

        readonly property real remaining: paused ? pausedRemaining : dueAt - root.now
        readonly property bool overdue: !paused && remaining <= 0

        // Only fires on a real change (not on initial binding), so pressing
        // Apply without touching the interval doesn't reset the timer.
        onIntervalMinChanged: root.reset(this)
    }

    Reminder {
        id: water
        key: "water"
        titleKey: "waterTitle"
        notifyKey: "waterNotify"
        intervalMin: root.cfg.waterIntervalMin
    }

    Reminder {
        id: stand
        key: "stand"
        titleKey: "standTitle"
        notifyKey: "standNotify"
        intervalMin: root.cfg.standIntervalMin
    }

    readonly property var reminders: [water, stand]

    // ---- Actions -------------------------------------------------------

    // State is persisted so a plasmashell restart keeps the timers running.
    function save(r) {
        root.cfg[r.key + "State"] = JSON.stringify({
            dueAt: r.dueAt,
            paused: r.paused,
            pausedRemaining: r.pausedRemaining,
            notified: r.notified
        });
    }

    function load(r) {
        let s = null;
        try {
            s = JSON.parse(root.cfg[r.key + "State"] || "null");
        } catch (e) {
            s = null;
        }
        if (!s || !s.dueAt) {
            reset(r);
            return;
        }
        r.dueAt = s.dueAt;
        r.paused = !!s.paused;
        r.pausedRemaining = s.pausedRemaining || 0;
        r.notified = !!s.notified;
    }

    function closeNotification(r) {
        if (r.notification) {
            r.notification.close();
            r.notification = null;
        }
    }

    function reset(r) {
        const t = Date.now();
        root.now = t;
        r.dueAt = t + r.intervalMin * 60000;
        r.paused = false;
        r.pausedRemaining = 0;
        r.notified = false;
        closeNotification(r);
        save(r);
    }

    function togglePause(r) {
        const t = Date.now();
        root.now = t;
        if (r.paused) {
            r.dueAt = t + r.pausedRemaining;
            r.paused = false;
        } else {
            r.pausedRemaining = Math.max(0, r.dueAt - t);
            r.paused = true;
        }
        save(r);
    }

    function notify(r) {
        r.notified = true;
        save(r);
        closeNotification(r);
        r.notification = notificationComponent.createObject(root, {
            reminder: r,
            title: tr(r.notifyKey),
            text: tr("notifyBody")
        });
        r.notification.sendEvent();
    }

    function statusText(r) {
        let status;
        if (r.paused) {
            status = tr("paused");
        } else if (r.overdue) {
            status = tr("now");
        } else {
            status = tr("at", Qt.formatTime(new Date(r.dueAt), "HH:mm"));
        }
        return tr(r.titleKey) + ": " + status;
    }

    Component {
        id: notificationComponent

        Notification {
            id: notif
            property QtObject reminder

            // Generic Plasma event: a custom eventId would need a .notifyrc
            // file installed system-wide, which a plasmoid package can't ship.
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "appointment-reminder"
            // QML owns this object; letting KNotification delete itself
            // would leave a dangling reference. We destroy it in onClosed.
            autoDelete: false

            actions: [
                NotificationAction {
                    label: root.tr("done")
                    onActivated: root.reset(notif.reminder)
                }
            ]

            onClosed: {
                if (notif.reminder && notif.reminder.notification === notif) {
                    notif.reminder.notification = null;
                }
                notif.destroy();
            }
        }
    }

    // ---- Clock ---------------------------------------------------------

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            const t = Date.now();
            const gap = t - root.lastTick;
            root.lastTick = t;
            root.now = t;

            // Timers don't fire during suspend, so a big gap between ticks
            // means the PC was asleep: you've certainly stood up by now.
            if (gap > root.cfg.idleResetMin * 60000) {
                root.reset(stand);
            }

            for (const r of root.reminders) {
                if (r.overdue && !r.notified) {
                    root.notify(r);
                }
            }
        }
    }

    Component.onCompleted: {
        load(water);
        load(stand);
        // After a reboot or a long time off there's no tick gap to detect,
        // so apply the same "you've stood up" rule from the saved due time.
        if (!stand.paused && Date.now() - stand.dueAt > cfg.idleResetMin * 60000) {
            reset(stand);
        }
    }

    // ---- UI ------------------------------------------------------------

    preferredRepresentation: compactRepresentation
    toolTipMainText: "Little Reminders"
    toolTipSubText: statusText(water) + "\n" + statusText(stand)
        + "\n\n" + tr("tooltipHint")

    compactRepresentation: RowLayout {
        spacing: Kirigami.Units.largeSpacing
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth

        ReminderChip {
            reminder: water
            iconSource: Qt.resolvedUrl("../icons/water.svg")
            showSeconds: root.cfg.showSeconds
            onDone: root.reset(water)
            onPauseToggled: root.togglePause(water)
        }

        ReminderChip {
            reminder: stand
            iconSource: Qt.resolvedUrl("../icons/stand.svg")
            showSeconds: root.cfg.showSeconds
            onDone: root.reset(stand)
            onPauseToggled: root.togglePause(stand)
        }
    }

    // v1 has no popup; clicks on the compact representation are the UI.
    fullRepresentation: Item {}
}
