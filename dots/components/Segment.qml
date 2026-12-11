import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.theme

Rectangle {
    id: root
    default property alias content: row.data
    property int pad: Prefs.barSegments ? 10 : 0
    property alias spacing: row.spacing
    property bool filled: Prefs.barSegments
    property bool clickable: false       
    signal clicked()
    property bool circle: false          

    implicitWidth: row.implicitWidth + pad * 2
    implicitHeight: 40

    readonly property bool isSegment: true
    readonly property var run: {
        const out = [];
        if (!parent) return out;
        const kids = parent.children;
        for (let i = 0; i < kids.length; i++)
            if (kids[i].isSegment && kids[i].visible) out.push(kids[i]);
        return out;
    }
    readonly property bool isFirst: run.length === 0 || run[0] === root
    readonly property bool isLast: run.length === 0 || run[run.length - 1] === root
    readonly property real full: Theme.pill(height)
    readonly property real inner: Math.min(Theme.r(Prefs.barSegmentInner), full)
    readonly property bool joined: Prefs.barSegmentShape === "joined"

    radius: circle ? height / 2 : (Prefs.barSegmentShape === "soft" ? Math.min(Theme.r(14), full) : full)
    topLeftRadius: joined && !isFirst && !circle ? inner : radius
    bottomLeftRadius: topLeftRadius
    topRightRadius: joined && !isLast && !circle ? inner : radius
    bottomRightRadius: topRightRadius

    Behavior on topLeftRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
    Behavior on topRightRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
    color: filled ? Config.fade(BarPrefs.capsuleBg, Prefs.barCapsuleOpacity) : "transparent"
    border.width: filled ? Prefs.barModuleBorder : 0
    border.color: Qt.alpha(Theme.outlineVariant, 0.9)

    readonly property real cTL: filled ? Math.max(0, topLeftRadius - pad) : -1
    readonly property real cBL: filled ? Math.max(0, bottomLeftRadius - pad) : -1
    readonly property real cTR: filled ? Math.max(0, topRightRadius - pad) : -1
    readonly property real cBR: filled ? Math.max(0, bottomRightRadius - pad) : -1
    readonly property real seam: filled ? Math.max(2, Theme.r(Prefs.barSegmentInner) - 2) : -1

    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.clickable
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }
}
