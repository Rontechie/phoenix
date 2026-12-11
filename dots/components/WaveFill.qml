import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property real fillLevel: 0          
    property real waveAmp: 0            
    property real phase: 0              
    property color color1: "white"      
    property color color2: "white"      

    readonly property var points: {
        const out = [];
        if (fillLevel <= 0.001 || width <= 0 || height <= 0) return out;
        const edge = width * Math.min(1, fillLevel);
        const n = 24;
        out.push(Qt.point(0, 0));
        for (let i = 0; i <= n; i++) {
            const t = i / n;
            let x = edge + waveAmp * Math.sin(2 * Math.PI * t + phase);
            out.push(Qt.point(Math.max(0, Math.min(width, x)), height * t));
        }
        out.push(Qt.point(0, height));
        return out;
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: Math.max(1, root.width)
                y2: 0
                GradientStop { position: 0; color: root.color2 }
                GradientStop { position: 1; color: root.color1 }
            }
            PathPolyline { path: root.points }
        }
    }
}
