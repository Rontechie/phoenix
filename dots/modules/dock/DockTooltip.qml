import QtQuick
import qs.theme

DockPopup {
    id: tooltip

    required property string label
    required property real dockScale

    implicitWidth: Math.min(tooltipText.implicitWidth + 18 * dockScale, 360 * dockScale)
    implicitHeight: tooltipText.implicitHeight + 10 * dockScale
    glassRadius: 9 * dockScale

    Rectangle {
        anchors.fill: parent
        radius: Theme.r(10) * tooltip.dockScale
        color: tooltip.glass ? "transparent" : Theme.m3onSurface
    }

    Text {
        font.family: Theme.fontBody
        id: tooltipText
        anchors.centerIn: parent
        width: tooltip.width - 18 * tooltip.dockScale
        elide: Text.ElideRight
        text: tooltip.label
        color: tooltip.glass ? Theme.m3onSurface : Theme.background
        font.pixelSize: 11 * tooltip.dockScale
        font.bold: true
    }
}
