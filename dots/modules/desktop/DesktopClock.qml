import QtQuick
import qs.config
import qs.services
import qs.theme
import qs.modules.desktop.clock

Item {
    id: root

    readonly property var info: WidgetClock.info(Prefs.clockWidgetStyle)
    readonly property real aspect: info.aspect
    readonly property int sz: Prefs.clockWidgetSize

    width: aspect >= 1 ? sz : Math.round(sz * aspect)
    height: aspect >= 1 ? Math.round(sz / aspect) : sz

    readonly property real freeW: Math.max(0, parent.width - width)
    readonly property real freeH: Math.max(0, parent.height - height)
    property bool dragging: false
    property real dragX: 0
    property real dragY: 0
    property real grabX: 0
    property real grabY: 0

    x: dragging ? dragX : (Prefs.clockWidgetX >= 0 ? Prefs.clockWidgetX * freeW : freeW / 2)
    y: dragging ? dragY : (Prefs.clockWidgetY >= 0 ? Prefs.clockWidgetY * freeH : Math.min(56, freeH))

    scale: dragging ? 1.03 : 1
    Behavior on scale {
        NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
    }

    Loader {
        id: face
        anchors.fill: parent
        sourceComponent: {
            switch (Prefs.clockWidgetStyle) {
            case "lumen": return cLumen;
            case "analog": return cAnalog;
            case "cookie": return cCookie;
            case "material": return cMaterial;
            case "stretched": return cStretched;
            case "lockscreen": return cLock;
            case "lockscreenWide": return cLockWide;
            case "digital": return cDigital;
            case "minimal": return cMinimal;
            default: return cMaterialAnalog;
            }
        }
    }

    Component { id: cMaterialAnalog; MaterialAnalogFace { anchors.fill: parent } }
    Component { id: cLumen; LumenFace { anchors.fill: parent } }
    Component { id: cAnalog; AnalogFace { anchors.fill: parent } }
    Component { id: cCookie; ClockWidget { anchors.fill: parent; size: Math.round(Math.min(width, height)) } }
    Component { id: cMaterial; MaterialFace { anchors.fill: parent } }
    Component { id: cStretched; StretchedFace { anchors.fill: parent } }
    Component { id: cLock; LockscreenFace { anchors.fill: parent } }
    Component { id: cLockWide; LockscreenFace { anchors.fill: parent; wide: true } }
    Component { id: cDigital; DigitalFace { anchors.fill: parent } }
    Component { id: cMinimal; MinimalFace { anchors.fill: parent } }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -6
        radius: Theme.r(24)
        color: "transparent"
        border.width: 1.5
        border.color: Qt.alpha(Theme.primary, 0.55)
        opacity: root.dragging || (!Prefs.clockWidgetLocked && drag.containsMouse) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        cursorShape: Prefs.clockWidgetLocked ? Qt.ArrowCursor : (root.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor)

        function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

        onPressed: m => {
            if (Prefs.clockWidgetLocked) return;
            const p = mapToItem(root.parent, m.x, m.y);
            root.grabX = p.x - root.x;
            root.grabY = p.y - root.y;
            root.dragX = root.x;
            root.dragY = root.y;
            root.dragging = true;
        }
        onPositionChanged: m => {
            if (!root.dragging) return;
            const p = mapToItem(root.parent, m.x, m.y);
            root.dragX = clamp(p.x - root.grabX, 0, root.freeW);
            root.dragY = clamp(p.y - root.grabY, 0, root.freeH);
        }
        onReleased: finish()
        onCanceled: finish()

        function finish() {
            if (!root.dragging) return;
            Prefs.clockWidgetX = root.freeW > 0 ? root.dragX / root.freeW : 0.5;
            Prefs.clockWidgetY = root.freeH > 0 ? root.dragY / root.freeH : 0;
            root.dragging = false;
        }
    }
}
