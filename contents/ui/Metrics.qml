pragma Singleton
import QtQuick
import org.kde.kirigami as Kirigami

// Every size used in the popup. Numbers are the design's pixels, scaled with
// the user's font (Kirigami's grid unit is 18 at the default size).
// Colors aren't here: they are Kirigami.Theme tokens, which depend on where
// each item sits.
QtObject {
    function px(n) {
        return Math.round(n * Kirigami.Units.gridUnit / 18);
    }

    // Both pages
    readonly property real gap: px(8)
    readonly property real smallGap: px(4)
    readonly property real blockGap: px(12)
    readonly property real iconSize: px(16)
    readonly property real iconGap: px(8)
    readonly property real titleHeight: px(24)
    readonly property real buttonHeight: px(32)
    readonly property real smallButton: px(24)
    // How far a small button sticks out so its icon meets the column's edge.
    readonly property real smallButtonOverhang: (smallButton - iconSize) / 2

    // Main page columns; the footer splits the middle one in two.
    readonly property real mainColumn: px(160)
    readonly property real snoozeColumn: px(88)
    readonly property real squareColumn: buttonHeight
    readonly property real countColumn: snoozeColumn - buttonHeight - gap
    readonly property real contentWidth: mainColumn + snoozeColumn + squareColumn + 2 * gap
    readonly property real inset: px(10)
    readonly property real snoozeIconGap: px(6)
    readonly property real progressHeight: px(6)

    // Statistics page
    readonly property real chartGap: px(16)
    readonly property real chartWidth: (contentWidth - chartGap) / 2
    readonly property real barGap: px(7)
    readonly property real barWidth: (chartWidth - 6 * barGap) / 7
    readonly property real barRadius: px(2)
    readonly property real maxBarHeight: px(77)
    readonly property real emptyBarHeight: px(2)
    readonly property real valueHeight: px(16)
    readonly property real captionHeight: px(16)
    readonly property real otherDaysOpacity: 0.4
    readonly property real goalLineOpacity: 0.7
    // Smallest top of a chart's scale, so a quiet week doesn't look full.
    readonly property int minScale: 8

    // Font sizes
    readonly property int titleFont: px(14)
    readonly property int statusFont: px(13)
    readonly property int countFont: px(16)
    readonly property int captionFont: px(12)
}
