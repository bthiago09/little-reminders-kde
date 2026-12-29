import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.notification
import "stats.js" as Stats
import "strings.js" as Strings
import "timefmt.js" as TimeFmt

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
        // Last alert of this cycle, in ms since epoch; 0 if none yet.
        property real alertedAt: 0
        // The open Notification object, if any, so a reset can close it.
        // A merged notification is shared by both reminders.
        property var notification: null
        // Interval the current cycle was started with; 0 until loaded.
        property int appliedInterval: 0

        readonly property real remaining: paused ? pausedRemaining : dueAt - root.now
        readonly property bool overdue: !paused && remaining <= 0

        // Restart only when the user really changed the interval. The binding
        // to the config also "changes" at startup (from the default above to
        // the configured value), which must not reset a running timer.
        onIntervalMinChanged: {
            if (appliedInterval > 0 && intervalMin !== appliedInterval) {
                root.reset(this);
            }
        }
    }

    Reminder {
        id: waterReminder
        key: "water"
        titleKey: "waterTitle"
        notifyKey: "waterNotify"
        intervalMin: root.cfg.waterIntervalMin
    }

    Reminder {
        id: standReminder
        key: "stand"
        titleKey: "standTitle"
        notifyKey: "standNotify"
        intervalMin: root.cfg.standIntervalMin
    }

    // Exposed as properties (ids aren't visible outside this file) for PopupView.
    readonly property QtObject water: waterReminder
    readonly property QtObject stand: standReminder
    readonly property var reminders: [water, stand]

    // ---- Daily history ---------------------------------------------------

    // Local day (yyyy-MM-dd) being counted; a new day starts at zero.
    property string currentDay: Stats.key(new Date())
    // Confirmed glasses and stand-ups per day; see stats.js for the format.
    // Always replaced, never changed in place, so bindings notice.
    property var history: ({})
    readonly property int glassCount: Stats.count(history, currentDay, "glasses")

    function parseState(json) {
        try {
            return JSON.parse(json || "null");
        } catch (e) {
            return null;
        }
    }

    function loadHistory() {
        const saved = parseState(cfg.historyState);
        if (saved) {
            history = saved;
            return;
        }
        // v2 kept only one day's glasses.
        const v2 = parseState(cfg.glassesState);
        if (v2 && v2.date && v2.count) {
            history = Stats.add({}, v2.date, "glasses", v2.count);
            cfg.historyState = JSON.stringify(history);
        }
    }

    function rollOverDay() {
        currentDay = Stats.key(new Date());
    }

    function addToday(field, delta) {
        rollOverDay();
        history = Stats.add(history, currentDay, field, delta);
        cfg.historyState = JSON.stringify(history);
    }

    // Counting only: neither of these touches a timer.
    function addGlass(delta) {
        addToday("glasses", delta);
    }

    function addStand(delta) {
        addToday("stands", delta);
    }

    function glassText() {
        return cfg.glassGoalEnabled ? glassCount + " / " + cfg.glassGoal : "" + glassCount;
    }

    // ---- Actions -------------------------------------------------------

    // State is persisted so a plasmashell restart keeps the timers running.
    function save(r) {
        cfg[r.key + "State"] = JSON.stringify({
            dueAt: r.dueAt,
            paused: r.paused,
            pausedRemaining: r.pausedRemaining,
            alertedAt: r.alertedAt,
            interval: r.appliedInterval
        });
    }

    function load(r) {
        const s = parseState(cfg[r.key + "State"]);
        if (!s || !s.dueAt) {
            reset(r);
            return;
        }
        r.dueAt = s.dueAt;
        r.paused = !!s.paused;
        r.pausedRemaining = s.pausedRemaining || 0;
        r.alertedAt = s.alertedAt || 0;
        // State saved by v1 has no interval; assume it matches the config.
        r.appliedInterval = s.interval || r.intervalMin;
        // The interval may have changed while the widget wasn't running.
        if (r.appliedInterval !== r.intervalMin) {
            reset(r);
        }
    }

    function closeNotification(r) {
        if (r.notification) {
            r.notification.close();
            r.notification = null;
        }
    }

    // Starts a fresh cycle. Used internally too (interval change, suspend),
    // so it must not count anything; user confirmations go through markDone.
    function reset(r) {
        r.appliedInterval = r.intervalMin;
        startCycle(r, r.intervalMin);
    }

    function startCycle(r, minutes) {
        const t = Date.now();
        now = t;
        r.dueAt = t + minutes * 60000;
        r.paused = false;
        r.pausedRemaining = 0;
        r.alertedAt = 0;
        closeNotification(r);
        save(r);
    }

    // The user confirmed they did it.
    function markDone(r) {
        reset(r);
        if (r === water) {
            addGlass(1);
        } else {
            addStand(1);
        }
    }

    // The user is back after a while. Being away means you've stood up, but it
    // isn't a confirmation, so it counts nothing. It says nothing about water:
    // if that's due, alert again as due now, because time away isn't lateness.
    // A timer paused by the user stays paused.
    function resumeAfterAway(r) {
        if (r.paused) {
            return;
        }
        if (r === stand) {
            reset(r);
        } else if (r.dueAt <= Date.now()) {
            startCycle(r, 0);
        }
    }

    function snooze(r) {
        startCycle(r, cfg.snoozeMin);
    }

    function togglePause(r) {
        const t = Date.now();
        now = t;
        if (r.paused) {
            r.dueAt = t + r.pausedRemaining;
            r.paused = false;
        } else {
            r.pausedRemaining = Math.max(0, r.dueAt - t);
            r.paused = true;
        }
        save(r);
    }

    function activate(r) {
        if (r.overdue) {
            markDone(r);
        } else {
            expanded = !expanded;
        }
    }

    // Sends one notification for all of `due`. With two reminders it shows
    // the merged text, and its buttons act on both.
    function notify(due) {
        const urgent = breaksThroughDnd;
        const withSound = cfg.alertSound === "always"
            || (cfg.alertSound === "repeats" && due.some(isLate));
        for (const r of due) {
            r.alertedAt = now;
            closeNotification(r);
            save(r);
        }
        const n = notificationComponent.createObject(root, {
            targets: due,
            title: due.length > 1 ? tr("bothNotify") : tr(due[0].notifyKey),
            text: tr("notifyBody"),
            urgency: urgent ? Notification.CriticalUrgency : Notification.NormalUrgency,
            // Urgent popups never leave by themselves and would cover the
            // fullscreen app; the next repeat brings it back.
            closeAfter: urgent ? 10000 : 0
        });
        if (withSound) {
            // A freedesktop sound name: Plasma plays it from the user's sound
            // theme, and mutes it along with the notification.
            n.setHint("sound-name", "message-new-instant");
        }
        for (const r of due) {
            r.notification = n;
        }
        n.sendEvent();
    }

    // First alert already sent or missed (e.g. held during fullscreen).
    function isLate(r) {
        return r.alertedAt > 0 || r.remaining <= -60000;
    }

    // Held back because of a fullscreen app, until it's overdue for too long.
    function isHeld(r) {
        return fullscreen && cfg.quietFullscreen
            && (cfg.fullscreenHoldMin === 0 || r.remaining > -cfg.fullscreenHoldMin * 60000);
    }

    // Overdue and never alerted, or ignored for long enough to insist.
    function needsAlert(r) {
        return r.overdue && !isHeld(r) && (r.alertedAt === 0
            || (cfg.repeatMin > 0 && now - r.alertedAt >= cfg.repeatMin * 60000));
    }

    // Alerts due now, as groups of reminders that share a notification.
    function dueAlerts() {
        const due = collectDue();
        // Both can be due at once by chance or after a quiet period, so
        // "never merge" has to split them here.
        return cfg.groupWindowMin > 0 && due.length > 0 ? [due] : due.map(r => [r]);
    }

    // Reminders to alert about, plus any other that's overdue too or due
    // within the merge window (pulled to now), so both alerts become one.
    function collectDue() {
        const due = reminders.filter(needsAlert);
        if (due.length === 0 || cfg.groupWindowMin <= 0) {
            return due;
        }
        for (const r of reminders) {
            if (due.indexOf(r) < 0 && !r.paused
                    && r.remaining <= cfg.groupWindowMin * 60000) {
                r.dueAt = Math.min(r.dueAt, now);
                due.push(r);
            }
        }
        return due;
    }

    // Tooltip line: absolute time ("at 16:10").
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

    // Popup line: relative time ("in 28 min", "2 min overdue").
    function popupStatus(r) {
        if (r.paused) {
            return tr("paused");
        }
        if (r.overdue) {
            const over = TimeFmt.minutesOver(r.remaining);
            return over < 1 ? tr("dueNow") : tr("overdueFor", over);
        }
        return tr("inMin", TimeFmt.minutesLeft(r.remaining));
    }

    Component {
        id: notificationComponent

        Notification {
            id: notif
            // Reminders this notification is about (one, or both if merged).
            property var targets: []
            // Closes by itself after this many ms; 0 leaves it to Plasma.
            property int closeAfter: 0

            readonly property Timer closeTimer: Timer {
                interval: notif.closeAfter
                running: notif.closeAfter > 0
                onTriggered: notif.close()
            }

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
                    onActivated: notif.targets.forEach(r => root.markDone(r))
                },
                NotificationAction {
                    label: root.tr("snoozeNotify", root.cfg.snoozeMin)
                    onActivated: notif.targets.forEach(r => root.snooze(r))
                }
            ]

            onClosed: {
                for (const r of notif.targets) {
                    if (r.notification === notif) {
                        r.notification = null;
                    }
                }
                notif.destroy();
            }
        }
    }

    // ---- Quiet moments ---------------------------------------------------

    readonly property bool screenLocked: lockWatcher.item ? lockWatcher.item.locked : false
    readonly property bool fullscreen: fullscreenWatcher.item ? fullscreenWatcher.item.fullscreen : false
    readonly property bool dnd: dndWatcher.item ? dndWatcher.item.active : false
    // Do Not Disturb was on before the fullscreen app, so it's the user's wish.
    property bool userDnd: false
    property bool dndLastTick: false
    // Plasma turns on Do Not Disturb over a focused fullscreen app and drops
    // normal notifications, so there only an urgent one is seen.
    readonly property bool breaksThroughDnd: fullscreen && dnd && !userDnd
    // When the screen was locked, in ms since epoch; 0 while unlocked.
    property real lockedAt: 0

    onScreenLockedChanged: {
        const t = Date.now();
        if (screenLocked) {
            lockedAt = t;
            return;
        }
        if (lockedAt > 0 && t - lockedAt >= cfg.idleResetMin * 60000) {
            reminders.forEach(resumeAfterAway);
        }
        lockedAt = 0;
    }

    // Loaded by file: both use Plasma modules with no stability promise, and
    // a missing one should cost only its feature, not the whole widget.
    Loader {
        id: lockWatcher
        source: "LockWatcher.qml"
    }

    Loader {
        id: fullscreenWatcher
        source: "FullscreenWatcher.qml"
    }

    Loader {
        id: dndWatcher
        source: "DndWatcher.qml"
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
                root.reminders.forEach(root.resumeAfterAway);
            }

            root.rollOverDay();

            // Two ticks in a row, because entering fullscreen changes both
            // values and Do Not Disturb may arrive first.
            if (!root.fullscreen) {
                root.userDnd = root.dnd && root.dndLastTick;
            }
            root.dndLastTick = root.dnd;

            // While locked, due reminders just stay red, so the alert goes
            // out on the first tick after it ends.
            if (!root.screenLocked) {
                root.dueAlerts().forEach(due => root.notify(due));
            }
        }
    }

    Component.onCompleted: {
        load(water);
        load(stand);
        loadHistory();
        // After a reboot or a long time off there's no tick gap to detect,
        // so apply the same rules based on the saved due times.
        reminders.filter(r => Date.now() - r.dueAt > cfg.idleResetMin * 60000)
            .forEach(resumeAfterAway);
    }

    // ---- UI ------------------------------------------------------------

    preferredRepresentation: compactRepresentation
    toolTipMainText: "Little Reminders"
    toolTipSubText: statusText(water) + "\n" + statusText(stand)
        + "\n" + tr("glassesTooltip", glassText())
        + "\n\n" + tr("tooltipHint")

    compactRepresentation: RowLayout {
        spacing: Kirigami.Units.largeSpacing
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth

        ReminderChip {
            reminder: root.water
            iconSource: Qt.resolvedUrl("../icons/water.svg")
            showSeconds: root.cfg.showSeconds
            onActivated: root.activate(root.water)
            onPauseToggled: root.togglePause(root.water)
        }

        ReminderChip {
            reminder: root.stand
            iconSource: Qt.resolvedUrl("../icons/stand.svg")
            showSeconds: root.cfg.showSeconds
            onActivated: root.activate(root.stand)
            onPauseToggled: root.togglePause(root.stand)
        }
    }

    fullRepresentation: PopupView {
        app: root
    }
}
