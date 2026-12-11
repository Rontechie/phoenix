import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.theme

Item {
    id: root
    property int size: 220
    implicitWidth: size
    implicitHeight: size

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    readonly property var outline: {
        const lobes = 9, amp = 0.055, steps = 240, r0 = size / 2;
        const pts = [];
        for (let i = 0; i <= steps; i++) {
            const t = i / steps * 2 * Math.PI;
            const r = r0 * (1 - amp + amp * Math.cos(lobes * t));
            pts.push(Qt.point(r0 + r * Math.cos(t), r0 + r * Math.sin(t)));
        }
        return pts;
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.primaryContainer
            strokeWidth: 0
            pathHints: ShapePath.PathSolid & ShapePath.PathNonIntersecting
            PathPolyline { path: root.outline }
        }
    }

    Repeater {
        model: [
            { t: "12", x: 0, y: -1 },
            { t: "3", x: 1, y: 0 },
            { t: "6", x: 0, y: 1 },
            { t: "9", x: -1, y: 0 }
        ]
        Text {
            required property var modelData
            x: root.width / 2 + modelData.x * root.width * 0.33 - width / 2
            y: root.height / 2 + modelData.y * root.height * 0.33 - height / 2
            text: modelData.t
            font.family: Theme.fontDisplay
            font.pixelSize: root.size * 0.15
            font.weight: Font.Bold
            color: Theme.m3onPrimaryContainer
            opacity: 0.8
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.62
        text: Qt.formatDate(clock.date, "ddd d")
        font.family: Theme.fontBody
        font.pixelSize: root.size * 0.07
        color: Theme.m3onPrimaryContainer
        opacity: 0.7
    }

    component Hand: Item {
        property real length: 60
        property real thickness: 6
        property color tint: Theme.m3onPrimaryContainer
        property real angle: 0

        anchors.fill: parent
        rotation: angle

        Rectangle {
            width: thickness
            height: length
            radius: Theme.pill(width)
            color: tint
            x: parent.width / 2 - width / 2
            y: parent.height / 2 - length
        }
    }

    Hand {
        length: root.size * 0.24
        thickness: 9
        angle: ((clock.hours % 12) + clock.minutes / 60) * 30
    }
    Hand {
        length: root.size * 0.36
        thickness: 6
        angle: (clock.minutes + clock.seconds / 60) * 6
    }
    Hand {
        length: root.size * 0.38
        thickness: 3
        tint: Theme.tertiary
        angle: clock.seconds * 6
    }

    Rectangle {
        anchors.centerIn: parent
        width: 16
        height: 16
        radius: Theme.r(8)
        color: Theme.primary
    }
}
