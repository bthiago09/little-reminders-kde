import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// The popup opened from the panel. First page: one block per reminder plus
// the daily glass counter. Second page: the statistics, in the same size.
// It holds no state; actions are forwarded to `app`.
// No background or colors of its own: Plasma draws the themed (and, with
// KWin's blur effect, blurred) dialog behind it.
StackLayout {
    id: popup

    // The PlasmoidItem from main.qml (reminders, actions and tr()).
    property var app

    readonly property var cfg: app.cfg

    // Fixed size. Plasma remembers a resized popup and restores it, so
    // without the maximums an old, wider saved size would win.
    Layout.preferredWidth: Metrics.contentWidth
    Layout.preferredHeight: implicitHeight
    Layout.minimumWidth: Metrics.contentWidth
    Layout.minimumHeight: implicitHeight
    Layout.maximumWidth: Metrics.contentWidth
    Layout.maximumHeight: implicitHeight

    // Always open on the reminders.
    Connections {
        target: popup.app
        function onExpandedChanged() {
            if (!popup.app.expanded) {
                popup.currentIndex = 0;
            }
        }
    }

    ColumnLayout {
        spacing: Metrics.blockGap

        Repeater {
            model: [
                { reminder: popup.app.water, icon: "../icons/water.svg", doneKey: "drank" },
                { reminder: popup.app.stand, icon: "../icons/stand.svg", doneKey: "stoodUp" }
            ]

            ReminderRow {
                required property var modelData

                reminder: modelData.reminder
                iconSource: Qt.resolvedUrl(modelData.icon)
                title: popup.app.tr(modelData.reminder.titleKey)
                status: popup.app.popupStatus(modelData.reminder)
                doneText: popup.app.tr(modelData.doneKey)
                snoozeText: popup.app.tr("snoozeShort", popup.cfg.snoozeMin)
                snoozeTip: popup.app.tr("snoozeNotify", popup.cfg.snoozeMin)
                pauseText: popup.app.tr("pause")
                resumeText: popup.app.tr("resume")

                onDone: popup.app.markDone(modelData.reminder)
                onSnooze: popup.app.snooze(modelData.reminder)
                onPauseToggled: popup.app.togglePause(modelData.reminder)
            }
        }

        Kirigami.Separator {
            Layout.preferredWidth: Metrics.contentWidth
            Layout.preferredHeight: 1
        }

        ColumnLayout {
            spacing: Metrics.smallGap

            // "−" lines up with the snooze buttons, "+" with play/pause.
            RowLayout {
                spacing: Metrics.gap

                RowLayout {
                    spacing: 0
                    Layout.fillWidth: false
                    Layout.preferredWidth: Metrics.mainColumn

                    PlasmaComponents.Label {
                        text: popup.app.tr("glassesToday")
                        font.pixelSize: Metrics.titleFont
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        Layout.leftMargin: Metrics.inset
                    }

                    PopupButton {
                        text: popup.app.tr("statistics")
                        icon.name: "view-statistics"
                        display: QQC2.AbstractButton.IconOnly
                        flat: true
                        onClicked: popup.currentIndex = 1
                    }
                }

                PopupButton {
                    text: popup.app.tr("removeGlass")
                    icon.name: "list-remove"
                    display: QQC2.AbstractButton.IconOnly
                    enabled: popup.app.glassCount > 0
                    onClicked: popup.app.addGlass(-1)
                }

                PlasmaComponents.Label {
                    text: popup.app.glassText()
                    font.bold: true
                    font.pixelSize: Metrics.countFont
                    font.features: { "tnum": 1 }
                    // "12 / 15" is wider than the design's bare number.
                    fontSizeMode: Text.HorizontalFit
                    horizontalAlignment: Text.AlignHCenter
                    Layout.preferredWidth: Metrics.countColumn
                }

                PopupButton {
                    text: popup.app.tr("addGlass")
                    icon.name: "list-add"
                    display: QQC2.AbstractButton.IconOnly
                    onClicked: popup.app.addGlass(1)
                }
            }

            PlasmaComponents.ProgressBar {
                visible: popup.cfg.glassGoalEnabled
                from: 0
                to: popup.cfg.glassGoal
                value: Math.min(popup.app.glassCount, popup.cfg.glassGoal)
                Layout.preferredWidth: Metrics.contentWidth
                Layout.preferredHeight: Metrics.progressHeight
            }
        }
    }

    StatsView {
        app: popup.app
        onBack: popup.currentIndex = 0
    }
}
