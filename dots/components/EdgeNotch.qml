import QtQuick
import QtQuick.Shapes

Shape {
    id: root
    property real bodyW: 100
    property real bodyH: 40
    property real radius: 20
    property real flare: 14
    property color fillColor: "black"
    property bool flip: false

    readonly property real f: Math.max(0, Math.min(flare, bodyH / 2))
    readonly property real r: Math.max(0, Math.min(radius, bodyW / 2, bodyH - f))

    width: bodyW + 2 * f
    height: bodyH
    preferredRendererType: Shape.CurveRenderer
    layer.enabled: true
    layer.samples: 4

    transform: Scale {
        origin.x: root.width / 2
        origin.y: root.height / 2
        yScale: root.flip ? -1 : 1
    }

    ShapePath {
        fillColor: root.fillColor
        strokeWidth: -1

        startX: 0
        startY: 0
        PathArc { x: root.f; y: root.f; radiusX: root.f; radiusY: root.f; direction: PathArc.Clockwise }
        PathLine { x: root.f; y: root.bodyH - root.r }
        PathArc { x: root.f + root.r; y: root.bodyH; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
        PathLine { x: root.f + root.bodyW - root.r; y: root.bodyH }
        PathArc { x: root.f + root.bodyW; y: root.bodyH - root.r; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
        PathLine { x: root.f + root.bodyW; y: root.f }
        PathArc { x: root.width; y: 0; radiusX: root.f; radiusY: root.f; direction: PathArc.Clockwise }
        PathLine { x: 0; y: 0 }
    }
}
