import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// Seven bars, one per day, ending today. Today's value is always shown;
// the other days show theirs on hover.
ColumnLayout {
    id: chart

    property url iconSource
    property string title
    // Text under the bars, e.g. "average: 5.2".
    property string summary
    // From stats.js week(): [{ date, value, isToday }].
    property var days: []
    // Draws a line at this value; 0 hides it.
    property int goal: 0
    // Shows −/+ next to the title to correct today's value.
    property bool adjustable: false
    property string lessText
    property string moreText
    // Locale used for the weekday letters.
    property var locale: Qt.locale()

    // −/+ clicked; `delta` is -1 or 1.
    signal adjusted(int delta)

    readonly property int todayValue: days.length > 0 ? days[days.length - 1].value : 0
    // The goal is included so its line always fits.
    readonly property real scaleMax: Math.max(Metrics.minScale, goal, ...days.map(d => d.value))

    spacing: Metrics.smallGap
    Layout.preferredWidth: Metrics.chartWidth
    Layout.fillWidth: false

    RowLayout {
        spacing: 0
        Layout.preferredHeight: Metrics.titleHeight
        Layout.rightMargin: chart.adjustable ? -Metrics.smallButtonOverhang : 0

        Kirigami.Icon {
            source: chart.iconSource
            isMask: true
            color: Kirigami.Theme.textColor
            Layout.preferredWidth: Metrics.iconSize
            Layout.preferredHeight: Metrics.iconSize
            Layout.rightMargin: Metrics.iconGap
        }

        PlasmaComponents.Label {
            text: chart.title
            font.bold: true
            font.pixelSize: Metrics.titleFont
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        PopupButton {
            visible: chart.adjustable
            text: chart.lessText
            icon.name: "list-remove"
            display: QQC2.AbstractButton.IconOnly
            flat: true
            subtle: true
            enabled: chart.todayValue > 0
            Layout.preferredWidth: Metrics.smallButton
            Layout.preferredHeight: Metrics.smallButton
            onClicked: chart.adjusted(-1)
        }

        PopupButton {
            visible: chart.adjustable
            text: chart.moreText
            icon.name: "list-add"
            display: QQC2.AbstractButton.IconOnly
            flat: true
            subtle: true
            Layout.preferredWidth: Metrics.smallButton
            Layout.preferredHeight: Metrics.smallButton
            onClicked: chart.adjusted(1)
        }
    }

    Item {
        id: plot

        // Taller than the design only when the main page is (progress bar).
        readonly property real barArea: height - Metrics.valueHeight

        Layout.preferredWidth: Metrics.chartWidth
        Layout.preferredHeight: Metrics.valueHeight + Metrics.maxBarHeight
        Layout.minimumHeight: Layout.preferredHeight
        Layout.fillHeight: true

        Repeater {
            model: chart.days

            // Hover area: the bar plus half a gap on each side, full height.
            Item {
                id: day

                required property var modelData
                required property int index

                // Whole pixels, or the bars get blurry edges.
                x: index * width - Math.floor(Metrics.barGap / 2)
                width: Metrics.barWidth + Metrics.barGap
                height: plot.height

                Rectangle {
                    id: bar
                    anchors.bottom: parent.bottom
                    x: Math.floor(Metrics.barGap / 2)
                    width: Metrics.barWidth
                    height: Math.max(Metrics.emptyBarHeight,
                                     plot.barArea * day.modelData.value / chart.scaleMax)
                    topLeftRadius: Math.min(Metrics.barRadius, height)
                    topRightRadius: topLeftRadius
                    // The accent color. highlightColor is the selection background,
                    // which some themes make too dull to tell from the popup.
                    color: Kirigami.Theme.focusColor
                    opacity: day.modelData.isToday ? 1 : Metrics.otherDaysOpacity
                }

                PlasmaComponents.Label {
                    visible: day.modelData.isToday || hover.hovered
                    anchors.bottom: bar.top
                    anchors.horizontalCenter: bar.horizontalCenter
                    height: Metrics.valueHeight
                    verticalAlignment: Text.AlignVCenter
                    text: day.modelData.value
                    font.bold: day.modelData.isToday
                    font.pixelSize: Metrics.statusFont
                }

                HoverHandler {
                    id: hover
                }
            }
        }

        Rectangle {
            readonly property real todayTop: plot.height
                - Math.max(Metrics.emptyBarHeight, plot.barArea * chart.todayValue / chart.scaleMax)
            readonly property bool crossesValue: y >= todayTop - Metrics.valueHeight && y <= todayTop

            visible: chart.goal > 0
            // Stops at yesterday's bar rather than striking today's number.
            width: crossesValue ? parent.width - Metrics.barWidth - Metrics.barGap : parent.width
            height: 1
            y: Math.round(plot.height - plot.barArea * chart.goal / chart.scaleMax)
            color: Kirigami.Theme.disabledTextColor
            opacity: Metrics.goalLineOpacity
        }
    }

    ColumnLayout {
        spacing: 0

        Item {
            Layout.preferredWidth: Metrics.chartWidth
            Layout.preferredHeight: Metrics.captionHeight

            Repeater {
                model: chart.days

                PlasmaComponents.Label {
                    required property var modelData
                    required property int index

                    x: index * width - Metrics.barGap / 2
                    width: Metrics.barWidth + Metrics.barGap
                    height: parent.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: chart.locale.dayName(modelData.date.getDay(), Locale.NarrowFormat)
                    font.pixelSize: Metrics.captionFont
                    font.bold: modelData.isToday
                    color: modelData.isToday ? Kirigami.Theme.textColor
                                             : Kirigami.Theme.disabledTextColor
                }
            }
        }

        PlasmaComponents.Label {
            text: chart.summary
            font.pixelSize: Metrics.captionFont
            color: Kirigami.Theme.disabledTextColor
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            Layout.preferredWidth: Metrics.chartWidth
            Layout.preferredHeight: Metrics.captionHeight
        }
    }
}
