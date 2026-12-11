import QtQuick
import qs.theme

Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 1
    signal moved(real v)

    implicitHeight: 40
    implicitWidth: 240

    readonly property real frac: to > from ? Math.max(0, Math.min(1, (value - from) / (to - from))) : 0
    readonly property real travel: Math.max(1, width - 16)

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        width: Math.max(0, handle.x - 6)
        height: 16
        radius: Theme.r(8)
        color: Theme.primary
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: handle.x + handle.width + 6
        width: Math.max(0, root.width - x)
        height: 16
        radius: Theme.r(8)
        color: Theme.secondaryContainer
    }

    Rectangle {
        id: handle
        anchors.verticalCenter: parent.verticalCenter
        width: mouse.pressed ? 2 : 4
        height: 36
        radius: Theme.pill(width)
        x: 8 + root.frac * root.travel - width / 2
        color: Theme.primary

        Behavior on width {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        function update(mx) {
            const f = Math.max(0, Math.min(1, (mx - 8) / root.travel));
            root.moved(root.from + f * (root.to - root.from));
        }
        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => { if (pressed) update(mouse.x); }
    }
}
