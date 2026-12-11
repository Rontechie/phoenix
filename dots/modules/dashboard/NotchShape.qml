import QtQuick
import QtQuick.Shapes

Shape {
    id: root
    property color fillColor: "black"
    property real flare: 22       
    property real radius: 28      
    property real extend: 0

    readonly property real f: Math.max(0, Math.min(flare, width / 2, height - extend))
    readonly property real r: Math.max(0, Math.min(radius, (width - 2 * f) / 2, height - extend - f))

    preferredRendererType: Shape.CurveRenderer
    layer.enabled: true
    layer.samples: 4

    ShapePath {
        fillColor: root.fillColor
        strokeWidth: -1

        startX: 0
        startY: 0
        PathLine { x: 0; y: root.extend }
        PathArc { x: root.f; y: root.extend + root.f; radiusX: root.f; radiusY: root.f; direction: PathArc.Clockwise }
        PathLine { x: root.f; y: root.height - root.r }
        PathArc { x: root.f + root.r; y: root.height; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
        PathLine { x: root.width - root.f - root.r; y: root.height }
        PathArc { x: root.width - root.f; y: root.height - root.r; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
        PathLine { x: root.width - root.f; y: root.extend + root.f }
        PathArc { x: root.width; y: root.extend; radiusX: root.f; radiusY: root.f; direction: PathArc.Clockwise }
        PathLine { x: root.width; y: 0 }
        PathLine { x: 0; y: 0 }
    }
}
