import QtQuick
import qs.components
import qs.theme

Item {
    id: root
    property string icon: ""
    property string name: ""
    property string status: ""
    property bool toggled: false
    property bool available: true
    property bool expanded: false
    property bool hasMenu: false
    property bool editing: false
    signal action()
    signal menu()

    readonly property bool split: expanded && hasMenu
    readonly property bool filled: toggled && !split
    readonly property color fg: filled ? Theme.m3onPrimary : Theme.m3onSurface

    implicitHeight: 56
    opacity: (available || editing) ? 1 : 0.4
    enabled: available && !editing

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: body.pressed ? Theme.r(10) : (root.filled ? Theme.r(14) : Theme.r(18))
        color: root.filled ? Theme.primary : Theme.surfaceContainerHighest
        scale: body.pressed ? 0.97 : 1

        Behavior on radius {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        Behavior on scale {
            SpringAnimation { spring: Theme.springStiffness * 1.4; damping: Theme.springDamping; epsilon: 0.002 }
        }
        Behavior on color {
            ColorAnimation { duration: Theme.durFast }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: body.pressed ? Theme.pressed : (body.containsMouse ? Theme.hover : "transparent")
        }
    }

    MouseArea {
        id: body
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                if (root.hasMenu) root.menu();
            } else if (root.split) {
                root.menu();
            } else {
                root.action();
            }
        }
    }

    Item {
        id: iconBox
        width: 44
        height: 44
        anchors.verticalCenter: parent.verticalCenter
        x: root.expanded ? 6 : (parent.width - width) / 2

        Rectangle {
            anchors.fill: parent
            radius: Theme.r(12)
            visible: root.split
            color: root.toggled ? Theme.primary : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
        }
        MaterialIcon {
            anchors.centerIn: parent
            text: root.icon
            size: 22
            fill: root.toggled ? 1 : 0
            color: root.split ? (root.toggled ? Theme.m3onPrimary : Theme.m3onSurface) : root.fg
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.split
            cursorShape: Qt.PointingHandCursor
            onClicked: root.action()
        }
    }

    Column {
        visible: root.expanded
        x: 56
        width: parent.width - 56 - 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: -1

        SText {
            width: parent.width
            text: root.name
            elide: Text.ElideRight
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: root.fg
        }
        SText {
            visible: root.status !== ""
            width: parent.width
            text: root.status
            elide: Text.ElideRight
            font.pixelSize: 11
            color: root.fg
            opacity: 0.8
        }
    }
}
