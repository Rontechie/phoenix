import QtQuick
import qs.services
import qs.theme

Item {
    id: root
    readonly property real dim: Math.min(width, height)
    readonly property bool showSeconds: WidgetClock.showSeconds
    readonly property date t: WidgetClock.now

    readonly property color dialColor: Theme.primaryContainer
    readonly property color hourColor: Theme.m3onSecondaryContainer
    readonly property color minuteColor: Theme.primary
    readonly property color indicatorColor: Theme.tertiary

    property int lastSecond: -1
    property real headAngle: 0
    property real tailAngle: 0

    function norm(a) { return ((a % 360) + 360) % 360; }

    function morphSecond(sec) {
        if (!showSeconds) return;
        if (morphAnim.running) {
            morphAnim.stop();
            headAngle = Math.round(norm(headAnim.to));
            tailAngle = headAngle;
        }
        const target = sec * 6;
        const diff = (target - Math.round(norm(tailAngle)) + 360) % 360;
        if (diff === 0) return;
        if (diff > 12) {
            headAngle = target;
            tailAngle = target;
            return;
        }
        headAnim.from = tailAngle;
        headAnim.to = tailAngle + diff;
        tailAnim.from = tailAngle;
        tailAnim.to = tailAngle + diff;
        morphAnim.restart();
    }

    onTChanged: {
        if (!showSeconds) return;
        const s = t.getSeconds();
        if (s !== lastSecond) {
            lastSecond = s;
            morphSecond(s);
        }
    }
    Component.onCompleted: {
        lastSecond = t.getSeconds();
        headAngle = lastSecond * 6;
        tailAngle = headAngle;
    }

    ParallelAnimation {
        id: morphAnim
        NumberAnimation { id: headAnim; target: root; property: "headAngle"; duration: 250; easing.type: Easing.OutCubic }
        SequentialAnimation {
            PauseAnimation { duration: 100 }
            NumberAnimation { id: tailAnim; target: root; property: "tailAngle"; duration: 250; easing.type: Easing.OutCubic }
        }
        onFinished: {
            root.headAngle = Math.round(root.norm(root.headAngle));
            root.tailAngle = root.headAngle;
        }
    }

    Canvas {
        id: dial
        anchors.fill: parent
        antialiasing: true
        property color fill: root.dialColor
        onFillChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const cx = width / 2, cy = height / 2, size = Math.min(width, height);
            const lobes = 12, rMid = size * 0.46, rAmp = size * 0.012, steps = 240;
            ctx.beginPath();
            for (let i = 0; i <= steps; i++) {
                const a = (i / steps) * Math.PI * 2;
                const r = rMid + rAmp * Math.cos(lobes * a);
                const x = cx + r * Math.sin(a), y = cy - r * Math.cos(a);
                if (i === 0) ctx.moveTo(x, y);
                else ctx.lineTo(x, y);
            }
            ctx.closePath();
            ctx.fillStyle = fill;
            ctx.fill();
        }
    }

    Canvas {
        anchors.fill: parent
        antialiasing: true
        visible: root.showSeconds
        z: 3
        property real head: root.headAngle
        property real tail: root.tailAngle
        property color col: root.indicatorColor
        onHeadChanged: requestPaint()
        onTailChanged: requestPaint()
        onColChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const cx = width / 2, cy = height / 2, size = Math.min(width, height);
            const r = size * 0.415, lw = size * 0.032;
            const a0 = (tail - 90) * Math.PI / 180, a1 = (head - 90) * Math.PI / 180;
            ctx.lineCap = "round";
            ctx.lineWidth = lw;
            ctx.strokeStyle = col;
            ctx.fillStyle = col;
            if (Math.abs(head - tail) < 0.5) {
                ctx.beginPath();
                ctx.arc(cx + r * Math.cos(a1), cy + r * Math.sin(a1), lw * 0.5, 0, Math.PI * 2);
                ctx.fill();
            } else {
                ctx.beginPath();
                ctx.arc(cx, cy, r, a0, a1, false);
                ctx.stroke();
            }
        }
    }

    Item {
        anchors.centerIn: parent
        z: 1
        rotation: (root.t.getHours() % 12) * 30 + root.t.getMinutes() * 0.5 + root.t.getSeconds() * (0.5 / 60)
        Behavior on rotation {
            RotationAnimation { duration: 400; direction: RotationAnimation.Clockwise; easing.type: Easing.OutCubic }
        }
        Rectangle {
            width: root.dim * 0.076
            height: root.dim * 0.24
            radius: width / 2
            color: root.hourColor
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.top
            anchors.bottomMargin: -width / 2
            antialiasing: true
        }
    }
    Item {
        anchors.centerIn: parent
        z: 2
        rotation: root.t.getMinutes() * 6 + root.t.getSeconds() * 0.1
        Behavior on rotation {
            RotationAnimation { duration: 400; direction: RotationAnimation.Clockwise; easing.type: Easing.OutCubic }
        }
        Rectangle {
            width: root.dim * 0.082
            height: root.dim * 0.36
            radius: width / 2
            color: root.minuteColor
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.top
            anchors.bottomMargin: -width / 2
            antialiasing: true
        }
    }
}
