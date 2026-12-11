import QtQuick
import QtQuick.Shapes
import qs.components
import qs.theme

Item {
    id: root
    property real value: 0
    property string icon: ""
    property color color: Theme.primary
    property color trackColor: Qt.alpha(Theme.m3onSurface, 0.12)
    property real stroke: 5

    implicitWidth: 56
    implicitHeight: 56

    readonly property real clamped: Math.max(0, Math.min(100, value))
    property real sweep: 360 * clamped / 100
    Behavior on sweep { SpringAnimation { spring: Theme.springStiffness; damping: Theme.springDamping * 1.6; epsilon: 0.3 } }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        layer.enabled: true
        layer.samples: 4

        ShapePath {
            strokeColor: root.trackColor
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: (root.width - root.stroke) / 2; radiusY: (root.height - root.stroke) / 2
                startAngle: -90; sweepAngle: 359.9
            }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: (root.width - root.stroke) / 2; radiusY: (root.height - root.stroke) / 2
                startAngle: -90; sweepAngle: Math.max(0.1, Math.min(359.9, root.sweep))
            }
        }
    }

    MaterialIcon {
        anchors.centerIn: parent
        text: root.icon
        fill: 1
        size: root.width * 0.38
        color: root.color
    }
}
