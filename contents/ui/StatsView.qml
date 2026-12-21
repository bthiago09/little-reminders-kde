import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "stats.js" as Stats

// The popup's second page: the last 7 days of glasses and stand-ups.
ColumnLayout {
    id: view

    // The PlasmoidItem from main.qml.
    property var app

    signal back()

    readonly property var cfg: app.cfg
    readonly property var locale: Qt.locale(app.lang)

    function averageText(field) {
        const value = Stats.average(app.history, app.currentDay, field);
        return app.tr("average", value.toLocaleString(locale, "f", 1));
    }

    function streakText() {
        const n = Stats.streak(app.history, app.currentDay, cfg.glassGoal);
        return app.tr("streak", n > Stats.keepDays ? Stats.keepDays + "+" : n);
    }

    spacing: Metrics.gap

    RowLayout {
        // With the button's overhang, the title starts where the charts' do.
        spacing: Metrics.iconGap - Metrics.smallButtonOverhang
        Layout.preferredWidth: Metrics.contentWidth
        Layout.preferredHeight: Metrics.titleHeight

        PopupButton {
            text: view.app.tr("back")
            icon.name: "go-previous"
            display: QQC2.AbstractButton.IconOnly
            flat: true
            Layout.preferredWidth: Metrics.smallButton
            Layout.preferredHeight: Metrics.smallButton
            Layout.leftMargin: -Metrics.smallButtonOverhang
            onClicked: view.back()
        }

        PlasmaComponents.Label {
            text: view.app.tr("lastDays")
            font.bold: true
            font.pixelSize: Metrics.titleFont
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        PlasmaComponents.Label {
            visible: view.cfg.glassGoalEnabled
            text: view.streakText()
            font.pixelSize: Metrics.statusFont
            color: Kirigami.Theme.disabledTextColor
        }
    }

    RowLayout {
        spacing: Metrics.chartGap

        WeekChart {
            iconSource: Qt.resolvedUrl("../icons/water.svg")
            title: view.app.tr("waterTitle")
            days: Stats.week(view.app.history, view.app.currentDay, "glasses")
            goal: view.cfg.glassGoalEnabled ? view.cfg.glassGoal : 0
            summary: view.averageText("glasses")
            locale: view.locale
        }

        WeekChart {
            iconSource: Qt.resolvedUrl("../icons/stand.svg")
            title: view.app.tr("standTitle")
            days: Stats.week(view.app.history, view.app.currentDay, "stands")
            summary: view.averageText("stands")
            locale: view.locale
            adjustable: true
            lessText: view.app.tr("oneLess")
            moreText: view.app.tr("oneMore")
            onAdjusted: delta => view.app.addStand(delta)
        }
    }
}
