import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// One reminder in the popup: a header (icon, title, status) over a row of
// three buttons in fixed columns, so pausing never moves anything.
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

    signal done()
    signal snooze()
    signal pauseToggled()

    readonly property bool overdue: reminder ? reminder.overdue : false
    readonly property bool paused: reminder ? reminder.paused : false

    spacing: Metrics.smallGap

    RowLayout {
        spacing: Metrics.iconGap
        Layout.preferredHeight: Metrics.titleHeight
        Layout.leftMargin: Metrics.inset
        Layout.rightMargin: Metrics.inset

        Kirigami.Icon {
            source: row.iconSource
            isMask: true
            color: row.overdue ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            Layout.preferredWidth: Metrics.iconSize
            Layout.preferredHeight: Metrics.iconSize
        }

        PlasmaComponents.Label {
            text: row.title
            font.bold: true
            font.pixelSize: Metrics.titleFont
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        PlasmaComponents.Label {
            text: row.status
            color: row.overdue ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.disabledTextColor
            font.bold: row.overdue
            font.pixelSize: Metrics.statusFont
        }
    }

    RowLayout {
        spacing: Metrics.gap

        PopupButton {
            text: row.doneText
            icon.name: "checkmark"
            alignLeft: true
            Layout.preferredWidth: Metrics.mainColumn
            onClicked: row.done()
        }

        PopupButton {
            text: row.snoozeText
            tip: row.snoozeTip
            icon.name: "chronometer"
            iconGap: Metrics.snoozeIconGap
            fontSize: Metrics.statusFont
            // Snoozing a paused timer would silently unpause it.
            enabled: !row.paused
            Layout.preferredWidth: Metrics.snoozeColumn
            onClicked: row.snooze()
        }

        PopupButton {
            text: row.paused ? row.resumeText : row.pauseText
            icon.name: row.paused ? "media-playback-start" : "media-playback-pause"
            display: QQC2.AbstractButton.IconOnly
            Layout.preferredWidth: Metrics.squareColumn
            onClicked: row.pauseToggled()
        }
    }
}
