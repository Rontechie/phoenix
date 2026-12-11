import QtQuick
import qs.components
import qs.theme

Item {
    id: root

    property string icon: ""
    property bool outlined: false
    property int size: outlined ? 52 : 60
    signal clicked()

    implicitWidth: size
    implicitHeight: size

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: mouse.pressed ? Theme.r(14) : (root.outlined ? Theme.pill(height) : Theme.r(20))
        scale: mouse.pressed ? 0.94 : 1
        color: root.outlined ? "transparent" : Theme.primaryContainer
        border.width: root.outlined ? 1.5 : 0
        border.color: Qt.alpha(Theme.m3onSurfaceVariant, 0.7)

        Behavior on radius {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        Behavior on scale {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.hover : "transparent")
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: root.icon
            size: root.outlined ? 22 : 26
            color: root.outlined ? Theme.m3onSurface : Theme.m3onPrimaryContainer
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
