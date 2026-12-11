import QtQuick
import QtQuick.Shapes

Shape {
    id: root
    property real bodyW: 100
    property real bodyH: 40
    property real radius: 20
    property real fillet: 14
    property color fillColor: "black"
    property bool mirror: false
    property bool flip: false
    property bool detached: false

    readonly property real f: detached ? Math.max(0, Math.min(fillet, bodyH / 2)) : Math.max(0, Math.min(fillet, bodyW / 2, bodyH / 2))
    readonly property real r: detached ? Math.max(0, Math.min(radius, bodyW / 2, bodyH - f)) : Math.max(0, Math.min(radius, bodyW - f, bodyH - f))

    readonly property real flatL: detached || mirror ? f + r : f
    readonly property real flatR: detached ? f + bodyW - r : (mirror ? bodyW : bodyW - r)

    width: detached ? bodyW + 2 * f : bodyW + f
    height: detached ? bodyH : bodyH + f
    preferredRendererType: Shape.CurveRenderer
    layer.enabled: true
    layer.samples: 4

    transform: Scale {
        origin.x: root.width / 2
        origin.y: root.height / 2
        xScale: root.mirror ? -1 : 1
        yScale: root.flip ? -1 : 1
    }

    ShapePath {
        fillColor: root.detached ? "transparent" : root.fillColor
        strokeWidth: -1

        startX: 0
        startY: 0
        PathLine { x: root.bodyW + root.f; y: 0 }
        PathArc { x: root.bodyW; y: root.f; radiusX: root.f; radiusY: root.f; direction: PathArc.Counterclockwise }
        PathLine { x: root.bodyW; y: root.bodyH - root.r }
        PathArc { x: root.bodyW - root.r; y: root.bodyH; radiusX: root.r; radiusY: root.r; direction: PathArc.Clockwise }
        PathLine { x: root.f; y: root.bodyH }
        PathArc { x: 0; y: root.bodyH + root.f; radiusX: root.f; radiusY: root.f; direction: PathArc.Counterclockwise }
        PathLine { x: 0; y: 0 }
    }

    ShapePath {
        fillColor: root.detached ? root.fillColor : "transparent"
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
