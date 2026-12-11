import QtQuick
import qs.components
import qs.theme

Item {
    id: root

    property string icon: ""
    property string text: ""
    property bool selected: false
    signal clicked()

    readonly property bool pressed: mouse.pressed
    readonly property bool hovered: mouse.containsMouse

    implicitWidth: 80
    implicitHeight: 60

    property real indicatorWidth: selected ? 64 : 0
    Behavior on indicatorWidth {
        NumberAnimation {
            duration: Theme.durMed
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.spatial
        }
    }

    Item {
        id: pillBox
        anchors.horizontalCenter: parent.horizontalCenter
        y: 2
        width: 64
        height: 32
        scale: root.pressed ? 0.92 : 1

        Behavior on scale {
            NumberAnimation {
                duration: Theme.durMed
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.spatial
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.pill(height)
            color: root.pressed ? Theme.pressed : (root.hovered && !root.selected ? Theme.hover : "transparent")
        }

        Rectangle {
            anchors.centerIn: parent
            visible: width > 0.5
            width: Math.max(0, root.indicatorWidth)
            height: parent.height
            radius: Theme.pill(height)
            color: Theme.secondaryContainer
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: root.icon
            size: 24
            fill: root.selected ? 1 : 0
            color: root.selected ? Theme.m3onSecondaryContainer : Theme.m3onSurfaceVariant
        }
    }

    Body {
        anchors.top: pillBox.bottom
        anchors.topMargin: 4
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: 12
        font.weight: root.selected ? Font.Bold : Font.Medium
        color: root.selected ? Theme.m3onSurface : Theme.m3onSurfaceVariant
        text: root.text
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
