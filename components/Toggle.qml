import QtQuick
import qs.theme

Item {
    id: root
    property bool checked: false
    signal clicked()

    implicitWidth: 52
    implicitHeight: 32

    Rectangle {
        anchors.fill: parent
        radius: Theme.pill(height)
        color: root.checked ? Theme.primary : Theme.surfaceContainerHighest
        border.width: root.checked ? 0 : 2
        border.color: Theme.m3onSurfaceVariant

        Behavior on color {
            ColorAnimation { duration: Theme.durFast }
        }

        Rectangle {
            id: thumb
            readonly property real d: mouse.pressed ? 28 : (root.checked ? 24 : 16)
            width: d
            height: d
            radius: Theme.pill(d)
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? parent.width - width - 4 : 16 - width / 2
            color: root.checked ? Theme.m3onPrimary : Theme.m3onSurfaceVariant

            Behavior on x {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on width {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on height {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on color {
                ColorAnimation { duration: Theme.durFast }
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
