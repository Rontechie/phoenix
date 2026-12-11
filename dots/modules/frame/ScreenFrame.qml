import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.theme

Variants {
    model: Quickshell.screens

    Scope {
        id: scope
        required property var modelData

        readonly property bool on: Prefs.screenFrame && Prefs.screenFrameSize > 0
        readonly property int size: Prefs.screenFrameSize
        readonly property color fill: BarPrefs.frameColor

        readonly property bool hugTop: BarPrefs.hugFramed && !Config.barAtBottom
        readonly property bool hugBottom: BarPrefs.hugFramed && Config.barAtBottom
        readonly property int barEdge: Prefs.barReserveSpace ? BarPrefs.hugSize : size

        PanelWindow {
            id: win
            screen: scope.modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            margins {
                top: scope.hugTop ? BarPrefs.hugSize : 0
                bottom: scope.hugBottom ? BarPrefs.hugSize : 0
            }
            visible: scope.on
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "phoenix-frame"
            WlrLayershell.layer: Prefs.screenFrameLayer === "overlay" ? WlrLayer.Overlay : WlrLayer.Top

            mask: Region {}

            readonly property real tS: scope.size
            readonly property real tT: scope.hugTop ? 0 : scope.size
            readonly property real tB: scope.hugBottom ? 0 : scope.size
            readonly property real r: Math.max(0, Math.min(Theme.r(Prefs.screenFrameRadius),
                (width - 2 * tS) / 2, (height - tT - tB) / 2))
            readonly property real inL: tS
            readonly property real inR: width - tS
            readonly property real inT: tT
            readonly property real inB: height - tB

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeWidth: -1
                    fillColor: scope.fill
                    fillRule: ShapePath.WindingFill
                    startX: 0
                    startY: 0
                    PathLine { x: win.width; y: 0 }
                    PathLine { x: win.width; y: win.height }
                    PathLine { x: 0; y: win.height }
                    PathLine { x: 0; y: 0 }

                    PathMove { x: win.inL + win.r; y: win.inT }
                    PathArc {
                        x: win.inL; y: win.inT + win.r
                        radiusX: win.r; radiusY: win.r
                        direction: PathArc.Counterclockwise
                    }
                    PathLine { x: win.inL; y: win.inB - win.r }
                    PathArc {
                        x: win.inL + win.r; y: win.inB
                        radiusX: win.r; radiusY: win.r
                        direction: PathArc.Counterclockwise
                    }
                    PathLine { x: win.inR - win.r; y: win.inB }
                    PathArc {
                        x: win.inR; y: win.inB - win.r
                        radiusX: win.r; radiusY: win.r
                        direction: PathArc.Counterclockwise
                    }
                    PathLine { x: win.inR; y: win.inT + win.r }
                    PathArc {
                        x: win.inR - win.r; y: win.inT
                        radiusX: win.r; radiusY: win.r
                        direction: PathArc.Counterclockwise
                    }
                    PathLine { x: win.inL + win.r; y: win.inT }
                }
            }
        }

        component Edge: PanelWindow {
            required property bool horizontal   
            required property bool atStart      
            required property int zone          
            screen: scope.modelData
            anchors {
                top: horizontal ? atStart : true
                bottom: horizontal ? !atStart : true
                left: horizontal ? true : atStart
                right: horizontal ? true : !atStart
            }
            visible: scope.on && Prefs.screenFrameReserve
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "phoenix-frame-space"
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: zone
            implicitWidth: horizontal ? 0 : zone
            implicitHeight: horizontal ? zone : 0
            color: "transparent"
            mask: Region {}
        }
        Edge { horizontal: true;  atStart: true;  zone: scope.hugTop ? scope.barEdge : scope.size }
        Edge { horizontal: true;  atStart: false; zone: scope.hugBottom ? scope.barEdge : scope.size }
        Edge { horizontal: false; atStart: true;  zone: scope.size }
        Edge { horizontal: false; atStart: false; zone: scope.size }
    }
}
