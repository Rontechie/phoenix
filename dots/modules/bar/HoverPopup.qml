import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.theme

PopupWindow {
    id: popup

    required property Item anchorItem
    property bool hoverSource: false
    property bool atBottom: false
    property bool allowed: true
    property int wantWidth: 280
    property int cardHeight: 160
    property var bar: null
    readonly property bool notch: Prefs.hoverCardNotch && bar !== null
    readonly property color cardFill: bar === null ? Theme.surfaceContainerHigh : bar.barFill
    readonly property real flare: notch ? (bar.notch ? bar.notchFillet : Theme.r(14)) : 0
    readonly property real minWidth: 240
    property real spanL: 0
    property real spanR: 100000
    readonly property int cardWidth: notch ? Math.round(Math.max(minWidth, Math.min(wantWidth, spanR - spanL - 2 * flare))) : wantWidth
    property real extra: 0
    property real shift: 0
    function measure(): void {
        extra = 0;
        shift = 0;
        if (!bar || !anchorItem || !bar.contentItem) return;
        const p = anchorItem.mapToItem(bar.contentItem, anchorItem.width / 2, atBottom ? 0 : anchorItem.height);
        extra = Math.max(0, atBottom ? p.y - bar.barTop : bar.barBottom - p.y);
        if (!notch) return;
        const s = bar.spanFor(anchorItem);
        spanL = s.l;
        spanR = s.r;
        const outer = cardWidth + 2 * flare;
        let c = p.x;
        if (spanR - spanL < outer) c = (spanL + spanR) / 2;
        else c = Math.max(spanL + outer / 2, Math.min(spanR - outer / 2, c));
        shift = c - p.x;
    }
    default property alias content: card.data

    readonly property bool cardHovered: cardHover.hovered
    readonly property bool wanted: (hoverSource || cardHovered) && allowed
    property bool open: false
    readonly property int gapPx: notch ? 0 : 8

    signal opened()
    signal closed()

    onWantedChanged: {
        if (wanted) {
            closeT.stop();
            openT.restart();
        } else {
            openT.stop();
            closeT.restart();
        }
    }
    Timer { id: openT; interval: 140; onTriggered: { popup.measure(); popup.open = true; } }
    Timer { id: closeT; interval: 300; onTriggered: popup.open = false }

    visible: open && anchorItem !== null
    color: "transparent"
    implicitWidth: cardWidth + 2 * flare
    implicitHeight: cardHeight + gapPx
    anchor.item: anchorItem
    anchor.rect.x: shift
    anchor.rect.y: atBottom ? -extra : 0
    anchor.rect.width: anchorItem ? anchorItem.width : 0
    anchor.rect.height: anchorItem ? anchorItem.height + extra : 0
    anchor.edges: atBottom ? Edges.Top : Edges.Bottom
    anchor.gravity: anchor.edges
    anchor.adjustment: PopupAdjustment.Slide | PopupAdjustment.Flip

    onVisibleChanged: {
        if (visible) {
            enter.restart();
            opened();
        } else {
            t = 0;
            closed();
        }
    }

    property real t: 0
    NumberAnimation {
        id: enter
        target: popup
        property: "t"
        from: 0
        to: 1
        duration: 260
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.spatial
    }

    Item {
        id: card
        x: popup.flare
        width: popup.cardWidth
        height: popup.cardHeight
        y: popup.atBottom ? 0 : popup.gapPx
        opacity: Math.min(1, popup.t * 1.6)
        scale: 0.92 + 0.08 * popup.t
        transformOrigin: popup.atBottom ? Item.Bottom : Item.Top

        HoverHandler { id: cardHover }

        EdgeNotch {
            visible: popup.notch
            z: -1
            x: -popup.flare
            y: 0
            bodyW: popup.cardWidth
            bodyH: popup.cardHeight
            radius: Theme.r(26)
            flare: popup.flare
            fillColor: popup.cardFill
            flip: popup.atBottom
        }
    }
}
