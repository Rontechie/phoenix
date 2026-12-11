import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.modules.bar.clock
import qs.modules.settings
import qs.services
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: !Config.barAtBottom
            bottom: Config.barAtBottom
            left: true
            right: true
        }
        readonly property bool solid: BarPrefs.style === "solid"
        readonly property bool notch: BarPrefs.style === "notch"
        readonly property real notchFillet: Theme.r(14)
        readonly property bool flush: solid || BarPrefs.hug || notch
        readonly property bool autoHide: Prefs.barAutoHide && !BarPrefs.hugFramed
        readonly property int barH: Prefs.barThickness - (solid ? 4 : 0) + Math.max(0, Math.ceil(row.implicitHeight) - 40)
        readonly property int edgeGap: flush ? 0 : Prefs.barMarginEdge
        readonly property int slack: notch ? Math.ceil(notchFillet) : flush ? 0 : (Prefs.barShadow ? 18 : 4)

        readonly property real barBottom: island.y + island.height
        readonly property real barTop: island.y
        readonly property color barFill: BarPrefs.hug ? BarPrefs.frameColor
            : notch ? island.notchFill
            : Config.fade(solid ? Theme.surfaceContainer : Theme.tileHigh, Prefs.barOpacity)

        function spanFor(item) {
            const c = item.mapToItem(contentItem, item.width / 2, 0).x;
            if (!notch) {
                const inset = island.radius;
                return { l: island.x + inset, r: island.x + island.width - inset };
            }
            const cands = [];
            if (notchLeft.visible) {
                const b = island.x + notchLeft.x;
                cands.push({ lo: b, hi: b + notchLeft.width, l: b + notchLeft.flatL, r: b + notchLeft.flatR });
            }
            if (notchCenter.visible) {
                const b = island.x + notchCenter.x;
                cands.push({ lo: b, hi: b + notchCenter.width, l: b + notchCenter.f + notchCenter.r, r: b + notchCenter.f + notchCenter.bodyW - notchCenter.r });
            }
            if (notchRight.visible) {
                const b = island.x + notchRight.x;
                cands.push({ lo: b, hi: b + notchRight.width, l: b + notchRight.flatL, r: b + notchRight.flatR });
            }
            let best = null;
            let bestD = 1e9;
            for (const k of cands) {
                const d = c < k.lo ? k.lo - c : (c > k.hi ? c - k.hi : 0);
                if (d < bestD) {
                    bestD = d;
                    best = k;
                }
            }
            return best ? { l: best.l, r: best.r } : { l: island.x, r: island.x + island.width };
        }

        property bool revealed: false
        readonly property bool hovered: hit.hovered
        onHoveredChanged: {
            if (hovered) { revealed = true; hideTimer.stop(); }
            else hideTimer.restart();
        }
        Timer {
            id: hideTimer
            interval: Math.max(1, Prefs.barAutoHideDelay)
            onTriggered: if (!win.hovered) win.revealed = false
        }
        Connections {
            target: Hyprland
            function onFocusedWorkspaceChanged() {
                if (!win.autoHide || !Prefs.barRevealOnWorkspace) return;
                win.revealed = true;
                hideTimer.interval = Math.max(1200, Prefs.barAutoHideDelay);
                hideTimer.restart();
            }
        }

        visible: Prefs.barAllMonitors || modelData === Quickshell.screens[0]
        Binding {
            target: BarPrefs
            property: "barEdge"
            when: win.visible
            value: win.notch || win.autoHide ? 0 : win.barH + win.edgeGap
        }
        exclusiveZone: BarPrefs.hugFramed ? -1 : (Prefs.barReserveSpace && !autoHide ? barH + edgeGap + slack : 0)
        implicitHeight: barH + edgeGap * 2 + slack
        color: "transparent"
        WlrLayershell.namespace: "phoenix-bar"
        WlrLayershell.layer: Prefs.barLayer === "overlay" ? WlrLayer.Overlay : WlrLayer.Top

        mask: Region { item: hit }
        Item {
            id: hit
            readonly property bool hovered: hh.hovered
            readonly property bool away: win.autoHide && !island.shown
            x: away ? 0 : island.x
            width: away ? win.width : island.width
            y: away && Config.barAtBottom ? win.height - 2 : 0
            height: away ? 2 : win.height
            HoverHandler { id: hh }
        }

        SystemClock {
            id: clock
            precision: Prefs.clockSeconds ? SystemClock.Seconds : SystemClock.Minutes
        }

        readonly property var hub: hoverHub
        HoverHub {
            id: hoverHub
            ctx: win
        }

        readonly property bool onDesktop: {
            const t = ToplevelManager.activeToplevel;
            if (!t || !t.activated) return true;
            const ws = Hyprland.focusedWorkspace;
            return !!(ws && ws.toplevels && ws.toplevels.values.length === 0);
        }
        readonly property string winTitle: {
            if (onDesktop) return "Desktop";
            const t = ToplevelManager.activeToplevel;
            return t.title || t.appId || "";
        }

        readonly property date now: clock.date
        readonly property var battery: UPower.displayDevice
        readonly property bool batteryOn: Prefs.showBattery && (battery ? (battery.ready && battery.isLaptopBattery) : false)

        function widgetShown(id) {
            switch (id) {
            case "launcher": return Prefs.showLauncherBtn;
            case "workspaces": return Prefs.showWorkspaces;
            case "buttons": return Prefs.showWallpaperBtn || Prefs.showSettingsBtn;
            case "window": return Prefs.showWindowTitle && winTitle !== "";
            case "media": return Prefs.showMedia && (Media.active || Prefs.mediaIdle);
            case "volume": return Prefs.showVolume;
            case "network": return true;
            case "bluetooth": return Bluetooth.defaultAdapter !== null;
            case "battery": return batteryOn || (Prefs.phoneStatus && PowerProfiles.profile !== PowerProfile.Balanced);
            case "date": return Prefs.showDate && !BarPrefs.clockFaceHasDate;
            case "notifs": return Prefs.showNotifs && Notifs.list.length > 0;
            case "stats": return Prefs.showStats && (Prefs.statsCpu || Prefs.statsMem || Prefs.statsDisk);
            case "clock": return Prefs.showClock;
            }
            return false;
        }

        Rectangle {
            id: island
            property bool ready: false
            readonly property bool shown: ready && (!win.autoHide || win.revealed)
            readonly property string style: BarPrefs.style
            readonly property bool wide: style !== "island"
            readonly property int edge: win.edgeGap

            readonly property bool hug: style === "hug"
            readonly property bool notch: style === "notch"
            readonly property bool detached: notch && width < parent.width - 0.5

            function cornerRadius() {
                if (hug) return 0;
                switch (Prefs.barCorners) {
                case "square": return 0;
                case "rounded": return Theme.r(16);
                case "pill": return Theme.pill(height);
                default: return style === "solid" ? 0 : (style === "floating" ? Theme.r(26) : Theme.pill(height));
                }
            }

            anchors.horizontalCenter: parent.horizontalCenter
            height: win.barH
            readonly property real leftW: leftZone.implicitWidth
            readonly property real centerW: centerZone.implicitWidth
            readonly property real rightW: rightZone.implicitWidth
            readonly property bool balance: BarPrefs.centerMiddle && centerW > 0
            readonly property real contentW: leftW + centerW + rightW + (balance ? Math.abs(leftW - rightW) : 0) + Prefs.barPadding * 2
            readonly property real centerX: Math.max(leftW, Math.min(row.width - rightW - centerW, (row.width - centerW) / 2))
            readonly property bool stretch: wide || Prefs.barWidth >= 0
            width: hug ? parent.width
                : Prefs.barWidth < 0
                ? (wide ? parent.width - (style === "solid" ? 0 : edge * 2) : contentW)
                : Math.round(Math.max(contentW, parent.width + (contentW - parent.width) * Math.min(100, Prefs.barWidth) / 100))
            radius: Math.min(height / 2, cornerRadius())
            readonly property bool clear: style === "island" && Prefs.barIslandTransparent
            color: hug ? BarPrefs.frameColor : (clear || notch) ? "transparent" : Config.fade(style === "solid" ? Theme.surfaceContainer : Theme.tileHigh, Prefs.barOpacity)
            border.width: (clear || hug || notch) ? 0 : Prefs.barBorderWidth > 0 ? Prefs.barBorderWidth : (Config.glass && style !== "solid" ? 1 : 0)
            border.color: Qt.alpha(Theme.outlineVariant, 0.45)

            layer.enabled: Prefs.barShadow && style !== "solid" && !hug && !clear && !notch
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.5)
                shadowBlur: 0.9
                shadowVerticalOffset: Config.barAtBottom ? -3 : 3
            }

            Behavior on width {
                NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on height {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on radius {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on color {
                ColorAnimation { duration: Theme.durFast }
            }

            y: shown ? (Config.barAtBottom ? parent.height - height - edge : edge)
                     : (Config.barAtBottom ? parent.height + 8 : -height - 8)
            Behavior on y {
                NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Component.onCompleted: ready = true

            readonly property color notchFill: Config.fade(Theme.tileHigh, Prefs.barOpacity)
            readonly property real notchR: Math.min(Theme.r(20), height / 2)
            function centerPad(first) {
                const shown = BarPrefs.layout.center.filter(e => e.type === "group"
                    ? e.items.some(i => win.widgetShown(i)) : win.widgetShown(e.id));
                if (shown.length === 0) return Prefs.barPadding;
                const e = first ? shown[0] : shown[shown.length - 1];
                return e.type === "widget" && e.id === "window" ? 16 : Prefs.barPadding;
            }

            CornerNotch {
                id: notchLeft
                visible: island.notch && island.leftW > 1
                bodyW: row.x + leftZone.x + leftZone.width + Prefs.barPadding
                bodyH: island.height
                radius: island.notchR
                fillet: win.notchFillet
                fillColor: island.notchFill
                detached: island.detached
                flip: Config.barAtBottom
                x: island.detached ? -f : 0
                y: Config.barAtBottom && !island.detached ? -f : 0
            }
            CornerNotch {
                id: notchRight
                visible: island.notch && island.rightW > 1
                bodyW: island.width - row.x - rightZone.x + Prefs.barPadding
                bodyH: island.height
                radius: island.notchR
                fillet: win.notchFillet
                fillColor: island.notchFill
                mirror: true
                detached: island.detached
                flip: Config.barAtBottom
                x: island.detached ? island.width + f - width : island.width - width
                y: Config.barAtBottom && !island.detached ? -f : 0
            }
            EdgeNotch {
                id: notchCenter
                visible: island.notch && island.centerW > 1
                readonly property real padL: island.centerPad(true)
                readonly property real padR: island.centerPad(false)
                bodyW: centerZone.width + padL + padR
                bodyH: island.height
                radius: island.notchR
                flare: win.notchFillet
                fillColor: island.notchFill
                flip: Config.barAtBottom
                x: row.x + centerZone.x - padL - f
                y: 0
            }

            RowLayout {
                id: row
                anchors.fill: parent
                anchors.leftMargin: Prefs.barPadding + (BarPrefs.hugFramed ? Prefs.screenFrameSize : 0)
                anchors.rightMargin: Prefs.barPadding + (BarPrefs.hugFramed ? Prefs.screenFrameSize : 0)
                spacing: 0

                RowLayout {
                    id: leftZone
                    spacing: 0
                    Layout.alignment: Qt.AlignVCenter
                Repeater {
                    id: leftRep
                    model: BarPrefs.layout.left
                    HugItem {
                        id: lh
                        required property var modelData
                        required property int index
                        trailing: island.notch && index === leftRep.count - 1 ? 0 : Prefs.barSpacing
                        shown: lg.shown
                        Layout.alignment: Qt.AlignVCenter
                        BarGroup {
                            id: lg
                            entry: lh.modelData
                            ctx: win
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                }

                Item {
                    Layout.fillWidth: !island.balance && island.stretch
                    Layout.preferredWidth: island.balance ? Math.max(0, island.centerX - island.leftW) : 0
                }

                RowLayout {
                    id: centerZone
                    spacing: 0
                    Layout.alignment: Qt.AlignVCenter
                Repeater {
                    id: centerRep
                    model: BarPrefs.layout.center
                    HugItem {
                        id: ch
                        required property var modelData
                        required property int index
                        trailing: island.notch && index === centerRep.count - 1 ? 0 : Prefs.barSpacing
                        shown: cg.shown
                        Layout.alignment: Qt.AlignVCenter
                        BarGroup {
                            id: cg
                            entry: ch.modelData
                            ctx: win
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                }

                Item {
                    Layout.fillWidth: island.stretch || island.balance
                }

                RowLayout {
                    id: rightZone
                    spacing: 0
                    Layout.alignment: Qt.AlignVCenter
                Repeater {
                    id: rightRep
                    model: BarPrefs.layout.right
                    HugItem {
                        id: rh
                        required property var modelData
                        required property int index
                        trailing: index === rightRep.count - 1 ? 0 : Prefs.barSpacing
                        shown: rg.shown
                        Layout.alignment: Qt.AlignVCenter
                        BarGroup {
                            id: rg
                            entry: rh.modelData
                            ctx: win
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
                }
            }
        }
    }
}
