import QtQuick
import qs.services
import qs.theme

Item {
    id: root
    readonly property date t: WidgetClock.now
    readonly property bool sec: WidgetClock.showSeconds

    component Hand: Rectangle {
        property real angle: 0
        anchors.bottom: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        transformOrigin: Item.Bottom
        rotation: angle
        radius: width / 2
        Behavior on rotation {
            RotationAnimation {
                duration: 1000
                direction: RotationAnimation.Clockwise
                easing.type: Easing.Linear
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Theme.tileHigh

        Hand {
            width: parent.width * 0.045
            height: parent.height * 0.32
            color: Theme.m3onSurface
            angle: (root.t.getHours() % 12) * 30 + root.t.getMinutes() * 0.5 + root.t.getSeconds() * (0.5 / 60)
        }
        Hand {
            width: parent.width * 0.03
            height: parent.height * 0.42
            color: Theme.m3onSurfaceVariant
            angle: root.t.getMinutes() * 6 + root.t.getSeconds() * 0.1
        }
        Hand {
            visible: root.sec
            width: parent.width * 0.015
            height: parent.height * 0.46
            color: Theme.primary
            angle: root.t.getSeconds() * 6
        }
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.05
            height: width
            radius: width / 2
            color: Theme.primary
        }
    }
}
