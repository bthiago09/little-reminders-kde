import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// The only button used in the popup. Set `flat` to drop the background and
// `display: IconOnly` to keep `text` just for the tooltip and screen readers.
PlasmaComponents.Button {
    id: button

    // Content starts at the left inset instead of being centered.
    property bool alignLeft: false
    property real iconGap: Metrics.iconGap
    property int fontSize: Metrics.titleFont
    // Dimmed like status text, for secondary actions.
    property bool subtle: false
    // Icon-only buttons explain themselves by default.
    property string tip: display === QQC2.AbstractButton.IconOnly ? text : ""

    readonly property color contentColor: subtle ? Kirigami.Theme.disabledTextColor
                                                 : Kirigami.Theme.textColor

    implicitWidth: Metrics.buttonHeight
    implicitHeight: Metrics.buttonHeight
    topPadding: 0
    bottomPadding: 0
    leftPadding: alignLeft ? Metrics.inset : 0
    rightPadding: leftPadding

    Accessible.name: tip || text
    QQC2.ToolTip.text: tip
    QQC2.ToolTip.visible: hovered && tip !== ""
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay

    contentItem: Item {
        RowLayout {
            anchors.verticalCenter: parent.verticalCenter
            x: button.alignLeft ? 0 : Math.round((parent.width - width) / 2)
            width: Math.min(parent.width, implicitWidth)
            spacing: button.iconGap

            Kirigami.Icon {
                source: button.icon.name
                isMask: true
                color: button.contentColor
                Layout.preferredWidth: Metrics.iconSize
                Layout.preferredHeight: Metrics.iconSize
            }

            PlasmaComponents.Label {
                visible: button.display !== QQC2.AbstractButton.IconOnly
                text: button.text
                color: button.contentColor
                font.pixelSize: button.fontSize
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }
}
