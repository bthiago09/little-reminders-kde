import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// One reminder in the panel: icon + remaining time.
// It only displays state and reports clicks; main.qml owns the logic.
MouseArea {
    id: chip

    // A `Reminder` from main.qml; reads `remaining`, `overdue` and `paused`.
    property QtObject reminder
    // Monochrome SVG, recolored with the theme (and red when overdue).
    property url iconSource
    // true: always mm:ss. false: whole minutes, mm:ss only in the last minute.
    property bool showSeconds: false

    // Left click: the user did it, restart the timer.
    signal done()
    // Middle click: pause or resume.
    signal pauseToggled()

    readonly property color tint: reminder && reminder.overdue
        ? Kirigami.Theme.negativeTextColor
        : Kirigami.Theme.textColor

    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    hoverEnabled: true
    opacity: reminder && reminder.paused ? 0.5 : 1

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight
    Layout.minimumWidth: implicitWidth
    Layout.fillHeight: true

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton) {
            chip.pauseToggled();
        } else {
            chip.done();
        }
    }

    function pad(n) {
        return n < 10 ? "0" + n : "" + n;
    }

    function mmss(ms) {
        const totalSec = Math.ceil(ms / 1000);
        return Math.floor(totalSec / 60) + ":" + pad(totalSec % 60);
    }

    function format(ms) {
        if (ms <= 0) {
            const over = -ms;
            return "+" + (showSeconds ? mmss(over) : Math.max(1, Math.floor(over / 60000)));
        }
        if (showSeconds || ms < 60000) {
            return mmss(ms);
        }
        return "" + Math.ceil(ms / 60000);
    }

    // Reserve a stable width so the panel doesn't jitter as digits change.
    TextMetrics {
        id: metrics
        font: label.font
        text: chip.showSeconds ? "+88:88" : "8:88"
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            source: chip.iconSource
            isMask: true
            color: chip.tint
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
        }

        PlasmaComponents.Label {
            id: label
            text: chip.reminder ? chip.format(chip.reminder.remaining) : ""
            color: chip.tint
            font.bold: chip.reminder ? chip.reminder.overdue : false
            font.features: { "tnum": 1 }
            horizontalAlignment: Text.AlignLeft
            Layout.minimumWidth: metrics.advanceWidth
        }
    }
}
