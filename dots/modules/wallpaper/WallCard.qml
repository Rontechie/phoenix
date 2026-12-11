import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Item {
    id: root
    property string path: ""
    property string name: ""
    property bool current: false
    property bool focusRing: false
    signal clicked()

    readonly property bool hot: mouse.containsMouse || focusRing

    ClippingRectangle {
        id: card
        anchors.fill: parent
        color: Theme.surfaceContainerHighest
        radius: mouse.pressed ? Theme.radiusSm : (root.hot || root.current ? Theme.radiusLg + Theme.r(6) : Theme.radiusMd)
        scale: mouse.pressed ? 0.96 : (root.hot ? 1.0 : 0.985)

        Behavior on radius {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        Behavior on scale {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }

        Image {
            anchors.fill: parent
            source: Wallpapers.thumbSource(root.path)
            sourceSize.width: 520
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            opacity: status === Image.Ready ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: Theme.durMed }
            }
        }

        Rectangle {
            visible: Wallpapers.isVideoPath(root.path)
            width: 28
            height: 28
            radius: Theme.r(14)
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 10
            color: Qt.rgba(0, 0, 0, 0.55)
            MaterialIcon {
                anchors.centerIn: parent
                text: "play_arrow"
                size: 18
                fill: 1
                color: "white"
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 52
            opacity: root.hot ? 1 : 0
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.65) }
            }
            Behavior on opacity {
                NumberAnimation { duration: Theme.durFast }
            }

            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 12
                text: root.name
                elide: Text.ElideMiddle
                font.family: Theme.fontBody
                font.pixelSize: 12
                font.weight: Font.Medium
                color: "white"
            }
        }

        Rectangle {
            width: 28
            height: 28
            radius: Theme.r(14)
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 10
            color: Theme.primary
            scale: root.current ? 1 : 0
            opacity: root.current ? 1 : 0
            Behavior on scale {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on opacity {
                NumberAnimation { duration: Theme.durFast }
            }
            MaterialIcon {
                anchors.centerIn: parent
                text: "check"
                size: 18
                fill: 1
                color: Theme.m3onPrimary
            }
        }
    }

    Rectangle {
        anchors.fill: card
        radius: card.radius
        scale: card.scale
        color: "transparent"
        border.width: root.current ? 3 : (root.focusRing ? 2 : 0)
        border.color: root.current ? Theme.primary : Theme.m3onSurface
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
