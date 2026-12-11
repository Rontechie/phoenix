import QtQuick
import qs.theme

Item {
    id: root
    property string label: ""
    property bool selected: false
    signal clicked()

    implicitHeight: 34
    implicitWidth: text.implicitWidth + 26

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: mouse.pressed ? Theme.radiusXs : Theme.pill(height)
        scale: mouse.pressed ? 0.95 : 1
        color: root.selected ? Theme.secondaryContainer : "transparent"
        border.width: root.selected ? 0 : 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.9)

        Behavior on radius {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        Behavior on scale {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        Behavior on color {
            ColorAnimation { duration: Theme.durFast }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.hover : "transparent")
        }
    }

    Text {
        id: text
        anchors.centerIn: parent
        text: root.label
        font.family: Theme.fontBody
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.selected ? Theme.m3onSecondaryContainer : Theme.m3onSurfaceVariant
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
