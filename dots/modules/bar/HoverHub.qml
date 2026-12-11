import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.theme

PopupWindow {
    id: root

    required property var ctx                      
    readonly property bool atBottom: Config.barAtBottom

    readonly property int openDelay: 60            
    readonly property int closeDelay: 220          
    readonly property int reopenWindow: 350        

    property Item netItem: null
    property Item btItem: null
    property Item batItem: null
    property Item statsItem: null
    property bool netHover: false
    property bool btHover: false
    property bool batHover: false
    property bool statsHover: false
    readonly property bool netOk: netItem !== null && netItem.visible && Prefs.netHoverCard
    readonly property bool btOk: btItem !== null && btItem.visible && Prefs.bluetoothHoverCard
    readonly property bool batOk: batItem !== null && batItem.visible && Prefs.batteryHoverCard
    readonly property bool statsOk: statsItem !== null && statsItem.visible && Prefs.statsHoverCard
    readonly property string hoverWid: (netHover && netOk) ? "network" : (btHover && btOk) ? "bluetooth"
        : (batHover && batOk) ? "battery" : (statsHover && statsOk) ? "stats" : ""

    function itemFor(wid: string): var { return wid === "network" ? netItem : wid === "bluetooth" ? btItem : wid === "battery" ? batItem : wid === "stats" ? statsItem : null; }
    function bodyFor(wid: string): var { return wid === "network" ? netLoader.item : wid === "bluetooth" ? btLoader.item : wid === "battery" ? batLoader.item : wid === "stats" ? statsLoader.item : null; }

    function register(wid: string, item: Item): void {
        if (wid === "network") netItem = item;
        else if (wid === "bluetooth") btItem = item;
        else if (wid === "battery") batItem = item;
        else if (wid === "stats") statsItem = item;
    }
    function unregister(wid: string, item: Item): void {
        if (wid === "network" && netItem === item) { netItem = null; netHover = false; }
        else if (wid === "bluetooth" && btItem === item) { btItem = null; btHover = false; }
        else if (wid === "battery" && batItem === item) { batItem = null; batHover = false; }
        else if (wid === "stats" && statsItem === item) { statsItem = null; statsHover = false; }
    }
    function setHover(wid: string, on: bool): void {
        if (wid === "network") netHover = on;
        else if (wid === "bluetooth") btHover = on;
        else if (wid === "battery") batHover = on;
        else if (wid === "stats") statsHover = on;
    }

    readonly property bool notch: Prefs.hoverCardNotch
    readonly property real flare: notch ? (ctx.notch ? ctx.notchFillet : Theme.r(14)) : 0
    readonly property color cardFill: ctx.barFill
    readonly property int gapPx: notch ? 0 : 8

    property bool open: false
    property string shownWid: ""        
    property bool switching: false      
    property real dir: 1                
    property bool snap: false           
    property real closedAt: 0
    property real t: 0                  

    property real tcx: 0
    property real tw: 280
    property real th: 160
    property real cardCx: tcx
    property real cardW: tw
    property real cardH: th
    readonly property real stretch: Math.min(16, Math.abs(tcx - cardCx) * 0.3)
    readonly property real cardTop: atBottom ? height - gapPx - cardH : gapPx

    readonly property var curBody: bodyFor(shownWid)
    readonly property real maxH: Math.max(netLoader.item ? netLoader.item.cardHeight : 0,
                                          btLoader.item ? btLoader.item.cardHeight : 0,
                                          batLoader.item ? batLoader.item.cardHeight : 0,
                                          statsLoader.item ? statsLoader.item.cardHeight : 0, 120)

    Behavior on cardCx {
        enabled: !root.snap
        NumberAnimation { duration: 460; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
    }
    Behavior on cardW {
        enabled: !root.snap
        NumberAnimation { duration: 400; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
    }
    Behavior on cardH {
        enabled: !root.snap
        NumberAnimation { duration: 340; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
    }

    function geometryFor(wid: string): var {
        const item = itemFor(wid);
        const body = bodyFor(wid);
        if (!item || !body || !ctx.contentItem) return null;
        const p = item.mapToItem(ctx.contentItem, item.width / 2, 0);
        let w = body.wantWidth;
        let c = p.x;
        if (notch) {
            const s = ctx.spanFor(item);
            w = Math.round(Math.max(240, Math.min(body.wantWidth, s.r - s.l - 2 * flare)));
            const outer = w + 2 * flare;
            if (s.r - s.l < outer) c = (s.l + s.r) / 2;
            else c = Math.max(s.l + outer / 2, Math.min(s.r - outer / 2, c));
        } else {
            c = Math.max(w / 2 + 8, Math.min(ctx.width - w / 2 - 8, c));
        }
        body.cardWidth = w;
        return { cx: c, w: w, h: body.cardHeight };
    }
    function remeasure(): void {
        if (!open || shownWid === "") return;
        const g = geometryFor(shownWid);
        if (!g) return;
        tcx = g.cx;
        tw = g.w;
        th = g.h;
    }
    Connections {
        target: root.curBody
        ignoreUnknownSignals: true
        function onCardHeightChanged() { root.remeasure(); }
    }
    Connections {
        target: root.ctx
        ignoreUnknownSignals: true
        function onWidthChanged() { root.remeasure(); }
    }

    function openNow(wid: string): void {
        const g = geometryFor(wid);
        if (!g) return;
        switching = false;
        dir = 1;
        snap = !visible;
        shownWid = wid;
        tcx = g.cx;
        tw = g.w;
        th = g.h;
        snap = false;
        open = true;
    }
    function retarget(wid: string): void {
        if (wid === shownWid) return;
        const g = geometryFor(wid);
        if (!g) return;
        dir = g.cx >= tcx ? 1 : -1;
        switching = true;
        shownWid = wid;
        tcx = g.cx;
        tw = g.w;
        th = g.h;
    }

    readonly property bool cardHovered: cardHover.hovered
    readonly property bool wanted: hoverWid !== "" || cardHovered

    onHoverWidChanged: {
        if (hoverWid === "") return;
        closeT.stop();
        if (open) retarget(hoverWid);
        else if (Date.now() - closedAt < reopenWindow) openNow(hoverWid);
        else openT.restart();
    }
    onWantedChanged: {
        if (wanted) {
            closeT.stop();
        } else {
            openT.stop();
            if (open) closeT.restart();
        }
    }
    Timer {
        id: openT
        interval: root.openDelay
        onTriggered: if (root.hoverWid !== "") root.openNow(root.hoverWid)
    }
    Timer {
        id: closeT
        interval: root.closeDelay
        onTriggered: {
            root.open = false;
            root.switching = false;
            root.closedAt = Date.now();
        }
    }

    onOpenChanged: {
        if (open) {
            leave.stop();
            enter.restart();
        } else {
            enter.stop();
            leave.restart();
        }
    }
    NumberAnimation {
        id: enter
        target: root
        property: "t"
        to: 1
        duration: 260
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.spatial
    }
    NumberAnimation {
        id: leave
        target: root
        property: "t"
        to: 0
        duration: 150
        easing.type: Easing.OutCubic
    }

    visible: (open || t > 0.001) && ctx.visible
    color: "transparent"
    implicitWidth: Math.max(1, ctx.width)
    implicitHeight: Math.ceil(maxH + gapPx)
    anchor.window: ctx
    anchor.rect.x: 0
    anchor.rect.y: atBottom ? ctx.barTop : ctx.barBottom - 1
    anchor.rect.width: implicitWidth
    anchor.rect.height: 1
    anchor.edges: atBottom ? (Edges.Top | Edges.Left) : (Edges.Bottom | Edges.Left)
    anchor.gravity: atBottom ? (Edges.Top | Edges.Right) : (Edges.Bottom | Edges.Right)
    anchor.adjustment: PopupAdjustment.None

    onVisibleChanged: {
        if (!visible) {
            shownWid = "";
            switching = false;
        }
    }

    mask: Region { item: card }

    Item {
        id: stage
        anchors.fill: parent
        opacity: Math.min(1, root.t * 1.6)
        transform: Scale {
            origin.x: root.cardCx
            origin.y: root.atBottom ? stage.height : 0
            xScale: 0.92 + 0.08 * root.t
            yScale: xScale
        }

        HoverHandler { id: cardHover }

        Item {
            id: card
            readonly property real bodyW: root.cardW + root.stretch
            x: root.cardCx - bodyW / 2 - root.flare
            y: root.cardTop
            width: bodyW + 2 * root.flare
            height: root.cardH

            EdgeNotch {
                visible: root.notch
                x: 0
                y: 0
                bodyW: card.bodyW
                bodyH: root.cardH
                radius: Theme.r(26)
                flare: root.flare
                fillColor: root.cardFill
                flip: root.atBottom
            }
            Rectangle {
                visible: !root.notch
                anchors.fill: parent
                radius: Theme.r(26)
                color: root.cardFill
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, 0.8)
            }
        }

        Loader {
            id: netLoader
            active: root.netItem !== null
            sourceComponent: NetworkPopup {
                hub: root
                active: root.open && root.shownWid === "network"
            }
        }
        Loader {
            id: btLoader
            active: root.btItem !== null
            sourceComponent: BluetoothPopup {
                hub: root
                active: root.open && root.shownWid === "bluetooth"
            }
        }
        Loader {
            id: statsLoader
            active: root.statsItem !== null
            sourceComponent: ResourcesPopup {
                hub: root
                active: root.open && root.shownWid === "stats"
            }
        }
        Loader {
            id: batLoader
            active: root.batItem !== null
            sourceComponent: BatteryPopup {
                hub: root
                active: root.open && root.shownWid === "battery"
            }
        }
    }
}
