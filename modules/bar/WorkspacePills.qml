import QtQuick
import Quickshell.Hyprland
import qs.components
import qs.config
import qs.theme

Item {
    id: root
    implicitWidth: totalW + pad * 2
    implicitHeight: shapes ? 32 : 20

    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1
    readonly property var occupiedIds: Array.from(Hyprland.workspaces.values).map(w => w.id)

    readonly property int pillH: shapes ? 29 : 20
    readonly property bool shapes: Prefs.workspaceStyle === "shapes"
    readonly property bool field: Prefs.workspaceStyle === "field"
    readonly property real pad: 0
    readonly property real actW: shapes ? dotW : activeW
    readonly property var shapeNames: ["Clover4Leaf", "Arrow", "Pill", "SoftBurst", "Diamond", "ClamShell", "Pentagon", "Circle", "Sunny", "Cookie6Sided"]
    function rad(h) { return Theme.pill(h); }
    readonly property color fieldLine: Qt.alpha(Theme.m3onSurface, 0.15)
    readonly property int dotW: shapes ? 29 : 20
    readonly property int activeW: 44
    readonly property int gap: shapes ? 0 : 6

    readonly property var layout: {
        const out = [];
        let x = 0;
        for (let id = 1; id <= Config.workspaceCount; id++) {
            const act = id === root.activeId;
            const vis = Prefs.workspaceShowEmpty || act || root.occupiedIds.includes(id);
            const w = act ? root.actW : dotW;
            out.push({ x: x, w: w, vis: vis });
            if (vis) x += w + gap;
        }
        return out;
    }
    readonly property real totalW: {
        let end = 0;
        for (const s of layout) if (s.vis) end = s.x + s.w;
        return end;
    }

    readonly property bool hasActive: activeId >= 1 && activeId <= layout.length
    readonly property real targetL: hasActive ? layout[activeId - 1].x : 0
    readonly property real targetR: hasActive ? layout[activeId - 1].x + actW : actW

    property real edgeL: targetL
    property real edgeR: targetR
    property bool ready: false
    Component.onCompleted: Qt.callLater(() => root.ready = true)

    readonly property bool slide: Prefs.workspaceSlide
    readonly property int leadMs: slide ? 280 : 0
    readonly property int trailMs: slide ? 440 : 0

    Behavior on edgeL {
        enabled: root.ready
        NumberAnimation {
            duration: root.targetL < root.edgeL ? root.leadMs : root.trailMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.effects
        }
    }
    Behavior on edgeR {
        enabled: root.ready
        NumberAnimation {
            duration: root.targetR > root.edgeR ? root.leadMs : root.trailMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.effects
        }
    }

    Repeater {
        model: Config.workspaceCount

        Rectangle {
            id: slot
            required property int index
            readonly property int wsId: index + 1
            readonly property var geo: root.layout[index] || ({ x: 0, w: root.dotW, vis: false })
            readonly property bool occupied: root.occupiedIds.includes(wsId)

            visible: geo.vis
            height: root.pillH
            x: geo.x + root.pad
            y: (root.implicitHeight - height) / 2
            width: geo.w
            radius: root.rad(height)
            color: root.shapes ? "transparent" : root.field
                ? Qt.alpha(Theme.m3onSurface, hit.containsMouse ? 0.16 : (occupied ? 0.1 : 0.05))
                : (occupied ? Qt.alpha(Theme.m3onSurfaceVariant, 0.55) : Qt.alpha(Theme.m3onSurfaceVariant, 0.22))
            border.width: root.field ? 1.2 : 0
            border.color: root.fieldLine

            Behavior on x {
                enabled: root.ready
                NumberAnimation { duration: root.trailMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects }
            }
            Behavior on width {
                enabled: root.ready
                NumberAnimation { duration: root.trailMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects }
            }
            Behavior on color {
                ColorAnimation { duration: Theme.durFast }
            }

            MaterialShape {
                id: dotShape
                visible: root.shapes
                anchors.centerIn: parent
                shape: root.shapeNames[slot.index % root.shapeNames.length]
                color: hit.containsMouse
                    ? Theme.m3onSurface
                    : Qt.alpha(Theme.m3onSurfaceVariant, slot.occupied ? 0.75 : 0.32)
                opacity: slot.wsId === root.activeId ? 0 : 1
                implicitSize: 0
                scale: 0.5
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                Behavior on opacity { NumberAnimation { duration: 120 } }
                Component.onCompleted: appear.start()
                ParallelAnimation {
                    id: appear
                    NumberAnimation { target: dotShape; property: "scale"; to: 1; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                    NumberAnimation { target: dotShape; property: "implicitSize"; to: 18; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                }
            }

            FieldUnderline {
                visible: root.field
                radius: slot.radius
                lineColor: Qt.alpha(Theme.m3onSurface, 0.3)
            }

            MouseArea {
                id: hit
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("workspace " + slot.wsId)
            }
        }
    }

    Rectangle {
        id: indicator
        visible: root.hasActive
        x: root.edgeL + root.pad
        y: (root.implicitHeight - height) / 2
        width: Math.max(0, root.edgeR - root.edgeL)
        height: root.pillH
        radius: root.rad(height)
        color: root.shapes ? "transparent" : root.field ? Qt.alpha(Theme.surface, 0.7) : Theme.primary
        border.width: root.field && !root.shapes ? 1.2 : 0
        border.color: root.fieldLine

        FieldUnderline {
            visible: root.field && !root.shapes
            radius: indicator.radius
            lineColor: Theme.primary
        }

        MaterialShape {
            visible: root.shapes
            anchors.centerIn: parent
            implicitSize: 29
            shape: root.shapeNames[(Math.max(root.activeId, 1) - 1) % root.shapeNames.length]
            color: Theme.primary
        }

        Text {
            anchors.centerIn: parent
            visible: Prefs.workspaceNumbers && (parent.width >= 28 || root.shapes)
            text: root.activeId
            font.family: Theme.fontDisplay
            font.pixelSize: root.shapes ? 13 : 12
            font.weight: Font.Bold
            color: root.shapes ? Theme.m3onPrimary : root.field ? Theme.m3onSurface : Theme.m3onPrimary
        }
    }

    component FieldUnderline: Item {
        id: ul
        property real radius: 6
        property color lineColor: "white"
        width: parent.width
        height: 2
        anchors.bottom: parent.bottom
        clip: true
        Rectangle {
            width: parent.width
            height: ul.parent.height
            radius: ul.radius
            anchors.bottom: parent.bottom
            color: "transparent"
            border.width: 2.5
            border.color: ul.lineColor
        }
    }
}
