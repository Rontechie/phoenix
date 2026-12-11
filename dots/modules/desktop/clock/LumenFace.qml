import QtQuick
import qs.services
import qs.theme

Item {
    id: root
    readonly property real dim: Math.min(width, height)
    readonly property bool showSeconds: WidgetClock.showSeconds

    readonly property color dialColor: Theme.surfaceContainerHigh
    readonly property color hourColor: Theme.m3onSecondaryContainer
    readonly property color minuteColor: Theme.primary
    readonly property color secondColor: Theme.tertiary
    readonly property color numberColor: Theme.m3onSurface

    property real hourAngle: 0
    property real minuteAngle: 0
    property real secondAngle: 0
    property var weights: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property var sources: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

    function angleDiff(a, b) {
        const d = Math.abs(a - b) % 360;
        return d > 180 ? 360 - d : d;
    }
    function beam(hand, target, spread) {
        const diff = angleDiff(hand, target);
        if (diff >= spread) return 0;
        const c = Math.cos((diff / spread) * (Math.PI / 2));
        return c * c;
    }
    function glowColor(src) { return src === 2 ? secondColor : (src === 1 ? minuteColor : hourColor); }

    function tick() {
        const d = new Date();
        const s = d.getSeconds(), m = d.getMinutes(), ms = d.getMilliseconds();
        const hAng = (d.getHours() % 12) * 30 + m * 0.5 + s * (0.5 / 60);
        const mAng = m * 6 + s * 0.1;
        const sAng = (s + ms / 1000) * 6;
        hourAngle = hAng;
        minuteAngle = mAng;
        secondAngle = sAng;
        const w = [], src = [];
        for (let k = 0; k < 12; k++) {
            const target = k * 30;
            const iH = beam(hAng, target, 45);
            const iM = beam(mAng, target, 40);
            const iS = showSeconds ? beam(sAng, target, 32) * 0.85 : 0;
            w.push(Math.max(iH, iM, iS));
            src.push((iS >= iH && iS >= iM) ? 2 : (iM >= iH ? 1 : 0));
        }
        weights = w;
        sources = src;
        glow.requestPaint();
    }

    Timer {
        interval: root.showSeconds ? 50 : 1000
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: root.tick()
    }

    Canvas {
        id: glow
        anchors.fill: parent
        antialiasing: true
        property color fill: root.dialColor
        onFillChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const cx = width / 2, cy = height / 2, S = Math.min(width, height);
            ctx.beginPath();
            ctx.arc(cx, cy, S * 0.435, 0, Math.PI * 2);
            ctx.fillStyle = fill;
            ctx.fill();
            ctx.save();
            ctx.beginPath();
            ctx.arc(cx, cy, S * 0.435, 0, Math.PI * 2);
            ctx.clip();
            for (let k = 0; k < 12; k++) {
                const v = root.weights[k] ?? 0;
                if (v < 0.01) continue;
                const col = root.glowColor(root.sources[k] ?? 0);
                const a = k * 30 * Math.PI / 180;
                const px = cx + S * 0.382 * Math.sin(a), py = cy - S * 0.382 * Math.cos(a);
                const g = ctx.createRadialGradient(px, py, 0, px, py, S * 0.15);
                g.addColorStop(0, Qt.rgba(col.r, col.g, col.b, v * 0.55));
                g.addColorStop(1, Qt.rgba(col.r, col.g, col.b, 0));
                ctx.fillStyle = g;
                ctx.fillRect(px - S * 0.15, py - S * 0.15, S * 0.3, S * 0.3);
            }
            ctx.restore();
        }
    }

    Repeater {
        model: 12
        Item {
            id: num
            required property int index
            readonly property int hourVal: index + 1
            readonly property real inten: root.weights[hourVal % 12] ?? 0
            readonly property int srcIdx: root.sources[hourVal % 12] ?? 0
            readonly property color activeColor: root.glowColor(srcIdx)
            readonly property real ang: (hourVal % 12) * 30 * Math.PI / 180
            readonly property real dist: root.dim * (0.382 + 0.028 * inten)
            width: root.dim * 0.11
            height: width
            x: root.width / 2 + dist * Math.sin(ang) - width / 2
            y: root.height / 2 - dist * Math.cos(ang) - height / 2
            visible: inten > 0.001

            Text {
                anchors.centerIn: parent
                text: num.hourVal
                font.family: Theme.fontDisplay
                font.pixelSize: root.dim * 0.054
                font.weight: Font.Bold
                color: num.inten > 0.5 ? root.numberColor : num.activeColor
                opacity: num.inten
            }
        }
    }

    component Hand: Item {
        property real angle: 0
        property real len: 0.3
        property real thick: 0.04
        property color tint: "white"
        anchors.centerIn: parent
        rotation: angle
        Rectangle {
            width: root.dim * thick
            height: root.dim * len
            radius: width / 2
            color: tint
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.top
            anchors.bottomMargin: -width / 2
            antialiasing: true
        }
    }

    Hand { z: 1; angle: root.hourAngle; len: 0.22; tint: root.hourColor }
    Hand { z: 2; angle: root.minuteAngle; len: 0.32; tint: root.minuteColor }
    Hand { z: 3; visible: root.showSeconds; angle: root.secondAngle; len: 0.38; thick: 0.016; tint: root.secondColor }
}
