import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// One reminder in the popup: a header (icon, title, status) over a row of
// three buttons. The button columns are sized by PopupView so every row and
// the footer line up, and pausing never moves anything.
// Display only: every text comes in translated, every click goes out as a signal.
ColumnLayout {
    id: row

    // A `Reminder` from main.qml; reads `overdue` and `paused`.
    property QtObject reminder
    property url iconSource
    property string title
    // e.g. "in 28 min", "2 min overdue", "paused".
    property string status
    // Label of the main button, e.g. "Drank" / "Stood up".
    property string doneText
    // Short snooze label ("+5 min") and its tooltip ("Snooze 5 min").
    property string snoozeText
    property string snoozeTip
    property string pauseText
    property string resumeText

    // Shared column sizes, set by PopupView.
    property real buttonHeight
    property real middleWidth

    signal done()
    signal snooze()
    signal pauseToggled()

    readonly property bool overdue: reminder ? reminder.overdue : false
    readonly property bool paused: reminder ? reminder.paused : false

    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        spacing: Kirigami.Units.smallSpacing
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.smallSpacing
        Layout.rightMargin: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            source: row.iconSource
            isMask: true
            color: row.overdue ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Kirigami.Units.iconSizes.small
        }

        PlasmaComponents.Label {
            text: row.title
            font.bold: true
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        PlasmaComponents.Label {
            text: row.status
            color: row.overdue ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.disabledTextColor
            font.bold: row.overdue
        }
    }

    RowLayout {
        spacing: Kirigami.Units.smallSpacing
        Layout.fillWidth: true

        PlasmaComponents.Button {
            text: row.doneText
            icon.name: "checkmark"
            Layout.fillWidth: true
            Layout.preferredHeight: row.buttonHeight
            onClicked: row.done()
        }

        PlasmaComponents.Button {
            icon.name: "chronometer"
            text: row.snoozeText
            // Snoozing a paused timer would silently unpause it.
            enabled: !row.paused
            Layout.preferredWidth: row.middleWidth
            Layout.preferredHeight: row.buttonHeight
            QQC2.ToolTip.text: row.snoozeTip
            QQC2.ToolTip.visible: hovered
            QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            onClicked: row.snooze()
        }

        PlasmaComponents.Button {
            icon.name: row.paused ? "media-playback-start" : "media-playback-pause"
            display: QQC2.AbstractButton.IconOnly
            text: row.paused ? row.resumeText : row.pauseText
            Layout.preferredWidth: row.buttonHeight
            Layout.preferredHeight: row.buttonHeight
            QQC2.ToolTip.text: text
            QQC2.ToolTip.visible: hovered
            QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            onClicked: row.pauseToggled()
        }
    }
}
