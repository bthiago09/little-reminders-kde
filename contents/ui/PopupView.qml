import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// The popup opened from the panel: one block per reminder plus the daily
// glass counter. It holds no state; actions are forwarded to `app`.
// No background or colors of its own: Plasma draws the themed (and, with
// KWin's blur effect, blurred) dialog behind it.
ColumnLayout {
    id: popup

    // The PlasmoidItem from main.qml (reminders, actions and tr()).
    property var app

    readonly property var cfg: app.cfg

    // Shared columns: [main button, fills] [snooze, fixed] [square].
    readonly property real buttonHeight: sizer.implicitHeight
    // Wide enough for the longest snooze label, so the column never changes width.
    readonly property real middleWidth: sizer.implicitWidth

    // Plasma remembers a resized popup's size and restores it; the maximums
    // keep an old, wider saved size from stretching the buttons.
    Layout.preferredWidth: Kirigami.Units.gridUnit * 18
    Layout.preferredHeight: implicitHeight
    Layout.minimumWidth: Kirigami.Units.gridUnit * 15
    Layout.minimumHeight: implicitHeight
    Layout.maximumWidth: Kirigami.Units.gridUnit * 22
    Layout.maximumHeight: implicitHeight
    spacing: Kirigami.Units.largeSpacing

    // Measures the snooze column; never shown.
    PlasmaComponents.Button {
        id: sizer
        visible: false
        icon.name: "chronometer"
        text: popup.app.tr("snoozeShort", 120)
    }

    Repeater {
        model: [
            { reminder: popup.app.water, icon: "../icons/water.svg", doneKey: "drank" },
            { reminder: popup.app.stand, icon: "../icons/stand.svg", doneKey: "stoodUp" }
        ]

        ReminderRow {
            required property var modelData

            Layout.fillWidth: true
            reminder: modelData.reminder
            iconSource: Qt.resolvedUrl(modelData.icon)
            title: popup.app.tr(modelData.reminder.titleKey)
            status: popup.app.popupStatus(modelData.reminder)
            doneText: popup.app.tr(modelData.doneKey)
            snoozeText: popup.app.tr("snoozeShort", popup.cfg.snoozeMin)
            snoozeTip: popup.app.tr("snoozeNotify", popup.cfg.snoozeMin)
            pauseText: popup.app.tr("pause")
            resumeText: popup.app.tr("resume")
            buttonHeight: popup.buttonHeight
            middleWidth: popup.middleWidth

            onDone: popup.app.markDone(modelData.reminder)
            onSnooze: popup.app.snooze(modelData.reminder)
            onPauseToggled: popup.app.togglePause(modelData.reminder)
        }
    }

    ColumnLayout {
        spacing: Kirigami.Units.smallSpacing
        Layout.fillWidth: true

        Kirigami.Separator {
            Layout.fillWidth: true
            Layout.bottomMargin: Kirigami.Units.smallSpacing
        }

        RowLayout {
            spacing: Kirigami.Units.smallSpacing
            Layout.fillWidth: true

            PlasmaComponents.Label {
                text: popup.app.tr("glassesToday")
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.smallSpacing
            }

            // Same width as the snooze column: "−" at its start, count centered after it.
            RowLayout {
                spacing: 0
                Layout.preferredWidth: popup.middleWidth

                PlasmaComponents.Button {
                    icon.name: "list-remove"
                    display: QQC2.AbstractButton.IconOnly
                    text: popup.app.tr("removeGlass")
                    enabled: popup.app.glassCount > 0
                    Layout.preferredWidth: popup.buttonHeight
                    Layout.preferredHeight: popup.buttonHeight
                    QQC2.ToolTip.text: text
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    onClicked: popup.app.addGlass(-1)
                }

                PlasmaComponents.Label {
                    text: popup.app.glassText()
                    font.bold: true
                    font.features: { "tnum": 1 }
                    horizontalAlignment: Text.AlignHCenter
                    Layout.fillWidth: true
                }
            }

            PlasmaComponents.Button {
                icon.name: "list-add"
                display: QQC2.AbstractButton.IconOnly
                text: popup.app.tr("addGlass")
                Layout.preferredWidth: popup.buttonHeight
                Layout.preferredHeight: popup.buttonHeight
                QQC2.ToolTip.text: text
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                onClicked: popup.app.addGlass(1)
            }
        }

        PlasmaComponents.ProgressBar {
            visible: popup.cfg.glassGoalEnabled
            from: 0
            to: popup.cfg.glassGoal
            value: Math.min(popup.app.glassCount, popup.cfg.glassGoal)
            Layout.fillWidth: true
        }
    }
}
