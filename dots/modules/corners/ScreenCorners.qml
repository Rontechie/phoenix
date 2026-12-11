import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        visible: Prefs.screenCorners && Theme.r(Prefs.screenCornerSize) > 0
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "phoenix-corners"
        WlrLayershell.layer: Prefs.screenCornerLayer === "overlay" ? WlrLayer.Overlay : WlrLayer.Top

        mask: Region {}

        readonly property real radius: Theme.r(Prefs.screenCornerSize)
        readonly property color fill: Prefs.screenCornerColor === "black" ? "#000000"
            : Prefs.screenCornerColor === "accent" ? Theme.primaryContainer
            : Theme.surface

        component Corner: Shape {
            id: corner
            required property int index
            required property real r
            required property color fill
            required property real screenW
            required property real screenH

            width: r
            height: r
            rotation: index * 90
            x: (index === 1 || index === 2) ? screenW - width : 0
            y: (index === 2 || index === 3) ? screenH - height : 0
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillColor: corner.fill
                startX: 0
                startY: 0
                PathLine { x: corner.r; y: 0 }
                PathArc {
                    x: 0
                    y: corner.r
                    radiusX: corner.r
                    radiusY: corner.r
                    direction: PathArc.Counterclockwise
                }
                PathLine { x: 0; y: 0 }
            }
        }

        Repeater {
            model: 4
            Corner {
                r: win.radius
                fill: win.fill
                screenW: win.width
                screenH: win.height
            }
        }
    }
}
