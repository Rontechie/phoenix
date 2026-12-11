import QtQuick
import qs.theme

Item {
    id: root

    property real value: 0              
    property bool wavy: true            
    property bool seekable: true
    property real amplitude: 3
    property real wavelength: 22
    property real lineWidth: 4
    property real gap: 6                
    property color color: Theme.primary
    property color trackColor: Qt.alpha(color, 0.35)
    property color thumbColor: color
    signal seek(real v)

    implicitHeight: 28

    property bool dragging: false
    property real dragValue: 0
    readonly property real shown: dragging ? dragValue : Math.max(0, Math.min(1, value))
    readonly property real tx: Math.max(lineWidth / 2, Math.min(width - lineWidth / 2, shown * width))

    property real phase: 0
    property real ampNow: wavy ? amplitude : 0
    Behavior on ampNow { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

    NumberAnimation on phase {
        from: 0
        to: Math.PI * 2
        duration: 1200
        loops: Animation.Infinite
        running: root.visible && (root.wavy || root.ampNow > 0.05)
    }

    onPhaseChanged: cv.requestPaint()
    onShownChanged: cv.requestPaint()
    onAmpNowChanged: cv.requestPaint()
    onColorChanged: cv.requestPaint()
    onTrackColorChanged: cv.requestPaint()
    onWidthChanged: cv.requestPaint()
    onHeightChanged: cv.requestPaint()

    Canvas {
        id: cv
        anchors.fill: parent
        antialiasing: true
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const lw = root.lineWidth, cy = height / 2, tx = root.tx, g = root.gap;
            ctx.lineCap = "round";
            ctx.lineJoin = "round";
            ctx.lineWidth = lw;

            if (tx + g < width - lw / 2) {
                ctx.strokeStyle = root.trackColor;
                ctx.beginPath();
                ctx.moveTo(tx + g, cy);
                ctx.lineTo(width - lw / 2, cy);
                ctx.stroke();
            }

            const end = tx - g;
            if (end > lw / 2) {
                ctx.strokeStyle = root.color;
                ctx.beginPath();
                const k = Math.PI * 2 / root.wavelength;
                for (let x = lw / 2; x <= end; x += 1.5) {
                    const ramp = Math.min(1, (x - lw / 2) / 10);
                    const y = cy + root.ampNow * ramp * Math.sin(k * x - root.phase);
                    if (x === lw / 2) ctx.moveTo(x, y);
                    else ctx.lineTo(x, y);
                }
                ctx.stroke();
            }
        }
    }

    Rectangle {
        width: 4
        height: Math.min(parent.height, 22)
        radius: 2
        x: root.tx - width / 2
        anchors.verticalCenter: parent.verticalCenter
        color: root.thumbColor
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.seekable
        cursorShape: root.seekable ? Qt.PointingHandCursor : Qt.ArrowCursor
        function frac(mx) { return Math.max(0, Math.min(1, mx / Math.max(1, width))); }
        onPressed: m => {
            root.dragging = true;
            root.dragValue = frac(m.x);
        }
        onPositionChanged: m => { if (root.dragging) root.dragValue = frac(m.x); }
        onReleased: {
            if (root.dragging) root.seek(root.dragValue);
            root.dragging = false;
        }
        onCanceled: root.dragging = false
    }
}
