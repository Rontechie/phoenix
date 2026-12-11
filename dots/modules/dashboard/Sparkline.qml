import QtQuick

Canvas {
    id: root
    property var samples: []
    property color lineColor: "white"
    property real fillAlpha: 0.1
    property real lineAlpha: 0.35

    onSamplesChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const n = samples.length;
        if (n < 2 || width <= 0 || height <= 0) return;
        const step = width / (n - 1);
        const y = v => height - (Math.max(0, Math.min(100, v)) / 100) * (height - 4) - 2;

        ctx.beginPath();
        ctx.moveTo(0, height);
        for (let i = 0; i < n; i++) ctx.lineTo(i * step, y(samples[i]));
        ctx.lineTo(width, height);
        ctx.closePath();
        ctx.globalAlpha = fillAlpha;
        ctx.fillStyle = lineColor;
        ctx.fill();

        ctx.beginPath();
        for (let i = 0; i < n; i++) {
            if (i === 0) ctx.moveTo(0, y(samples[0]));
            else ctx.lineTo(i * step, y(samples[i]));
        }
        ctx.globalAlpha = lineAlpha;
        ctx.lineWidth = 1.5;
        ctx.strokeStyle = lineColor;
        ctx.stroke();
    }
}
