import QtQuick
import QtQuick.Layouts
import qs.config
import qs.theme

Rectangle {
    id: root
    default property alias content: row.data
    property int pad: 4
    property int padL: pad
    property int padR: pad
    property alias spacing: row.spacing
    property bool clickable: false
    signal clicked()

    implicitWidth: row.implicitWidth + padL + padR
    implicitHeight: 40
    radius: Theme.pill(height)
    color: Theme.surfaceContainerHighest
    border.width: Prefs.barSegments ? 0 : Prefs.barModuleBorder
    border.color: Qt.alpha(Theme.outlineVariant, 0.9)

    MouseArea {
        id: hit
        anchors.fill: parent
        z: -1
        enabled: root.clickable
        hoverEnabled: true
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
    Rectangle {
        anchors.fill: parent
        z: -1
        radius: root.radius
        color: hit.pressed ? Theme.pressed : (hit.containsMouse ? Theme.hover : "transparent")
        visible: root.clickable
    }

    RowLayout {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: root.padL + Math.max(0, (root.width - root.implicitWidth) / 2)
        spacing: 6
    }
}
