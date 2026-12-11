import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.config
import qs.modules.settings
import qs.services
import qs.theme

Variants {
    id: dockRoot
    model: Prefs.dockAllMonitors ? Quickshell.screens : [Quickshell.screens[0]]

    PanelWindow {
        id: dockWindow
        required property var modelData
        screen: modelData

        visible: Prefs.showDock

        WlrLayershell.namespace: "phoenix-dock"
        WlrLayershell.layer: WlrLayer.Top

        readonly property string cfgPosition: Prefs.dockPosition
        readonly property bool isHorizontal: cfgPosition === "bottom" || cfgPosition === "top"
        readonly property string cfgAlignment: Prefs.dockAlignment   

        anchors {
            bottom: cfgPosition === "bottom"
            top:    cfgPosition === "top"
            left:   cfgPosition === "left"
            right:  cfgPosition === "right"
        }

        readonly property real cfgMargin: Prefs.dockMargin
        readonly property real cfgIconSize: Prefs.dockIconSize
        readonly property real cfgItemSpacing: Prefs.dockSpacing
        readonly property real cfgPadding: Prefs.dockPadding
        readonly property bool cfgShowBackground: Prefs.dockBackground
        readonly property bool cfgShowBorder: Prefs.dockBorder
        readonly property string cfgIndicator: Prefs.dockIndicator
        readonly property bool cfgLiquidGlass: Prefs.dockGlass && cfgShowBackground && !Prefs.dockIslands
        readonly property real dockScale: Prefs.dockScale

        readonly property bool magnify: Prefs.dockMagnification
        readonly property bool fullSpan: magnify || cfgAlignment !== "center"
        readonly property real lensRoom: magnify ? Math.ceil(cfgIconSize * dockScale * (Prefs.dockMagnificationScale - 1)) : 0
        readonly property var lens: dockLens

        DockLens {
            id: dockLens
            lensOn: dockWindow.magnify
            hovered: dockHover.hovered && !dockWindow.isDragging && !dockWindow.contextMenuVisible
            size: dockWindow.cfgIconSize * dockWindow.dockScale
            spacing: dockWindow.cfgItemSpacing * dockWindow.dockScale
            count: dockWindow.dockItems.length
            rowLength: dockWindow.isHorizontal ? dockRow.implicitWidth : dockRow.implicitHeight
            appsOffset: {
                const first = dockRepeater.count > 0 ? dockRepeater.itemAt(0) : null;
                return first ? (dockWindow.isHorizontal ? first.x : first.y) : 0;
            }
            windowLength: dockWindow.isHorizontal ? dockWindow.width : dockWindow.height
            padding: dockWindow.cfgPadding * dockWindow.dockScale
            alignment: dockWindow.cfgAlignment
        }

        readonly property real windowScreenX: {
            if (isHorizontal) return fullSpan ? 0 : (screen.width - implicitWidth) / 2;
            return cfgPosition === "left" ? hideOffset : screen.width - hideOffset - implicitWidth;
        }
        readonly property real windowScreenY: {
            if (!isHorizontal) return fullSpan ? 0 : (screen.height - implicitHeight) / 2;
            return cfgPosition === "top" ? hideOffset : screen.height - hideOffset - implicitHeight;
        }

        readonly property bool hideTrackingEnabled: Prefs.dockAutoHide || Prefs.dockIntelligentHide
        readonly property bool hasOverlappingWindow: {
            if (!hideTrackingEnabled) return false;
            const mon = Hyprland.monitorFor(screen);
            const ws = mon ? mon.activeWorkspace : null;
            return ws && ws.toplevels ? ws.toplevels.values.length > 0 : false;
        }
        readonly property bool shouldHide: {
            if (dockContainsMouse || contextMenuVisible || isDragging || previewIndex >= 0) return false;
            return hideTrackingEnabled ? hasOverlappingWindow : false;
        }
        readonly property real dockThickness: (isHorizontal ? dockContent.implicitHeight : dockContent.implicitWidth) / dockScale
        property real hideOffset: shouldHide ? -Math.max(0, dockThickness * dockScale - 2) : (hideTrackingEnabled ? 0 : cfgMargin * dockScale)
        Behavior on hideOffset { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

        margins {
            bottom: cfgPosition === "bottom" ? hideOffset : 0
            top:    cfgPosition === "top"    ? hideOffset : 0
            left:   cfgPosition === "left"   ? hideOffset : 0
            right:  cfgPosition === "right"  ? hideOffset : 0
        }

        color: "transparent"
        mask: Region { item: inputZone }
        readonly property real bounceRoom: 22 * dockScale
        implicitWidth:  isHorizontal ? (fullSpan ? screen.width : dockContent.implicitWidth) : (dockThickness * dockScale + bounceRoom + lensRoom)
        implicitHeight: isHorizontal ? (dockThickness * dockScale + bounceRoom + lensRoom) : (fullSpan ? screen.height : dockContent.implicitHeight)
        exclusiveZone: hideTrackingEnabled ? -1 : dockThickness * dockScale

        readonly property bool dockContainsMouse: dockHover.hovered

        readonly property var dockItems: DockState.dockItems
        readonly property var pinnedApps: DockState.pinnedApps
        property int contextMenuIndex: -1
        property bool contextMenuVisible: false
        property int previewIndex: -1
        onDockItemsChanged: previewIndex = -1

        readonly property bool islands: Prefs.dockIslands && cfgShowBackground
        readonly property real islandPad: cfgPadding * dockScale
        readonly property real islandGap: Math.max(0, islandPad * 2 + (Prefs.dockIslandGap - cfgItemSpacing * 2) * dockScale)
        function anyShown(rep) {
            for (let i = 0; i < rep.count; i++) {
                const it = rep.itemAt(i);
                if (it && it.visible) return true;
            }
            return false;
        }
        function span(rep) {
            let a = Infinity, b = -Infinity;
            for (let i = 0; i < rep.count; i++) {
                const it = rep.itemAt(i);
                if (!it || !it.visible) continue;
                const at = isHorizontal ? it.x : it.y;
                a = Math.min(a, at);
                b = Math.max(b, at + (isHorizontal ? it.width : it.height));
            }
            return b > a ? { at: a, len: b - a } : null;
        }

        property int dragFromIndex: -1
        property int dragOverIndex: -1
        property bool isDragging: false
        property real dragGlobalX: 0
        property real dragGlobalY: 0
        property string dragIcon: ""

        DockGhostIcon {
            isDragging: dockWindow.isDragging
            dragIcon: dockWindow.dragIcon
            dragGlobalX: dockWindow.dragGlobalX
            dragGlobalY: dockWindow.dragGlobalY
            dockScale: dockWindow.dockScale
        }

        function shouldShowPinnedSeparator(itemIndex) {
            if (itemIndex === 0 || itemIndex >= dockItems.length) return false;
            var prev = dockItems[itemIndex - 1];
            var curr = dockItems[itemIndex];
            return !!(prev && curr && prev.isPinned && !curr.isPinned && !prev.isModule && !curr.isModule);
        }

        readonly property var moduleMap: ({
            "Launcher": launcherModule,
            "Media": mediaModule,
            "Tray": trayModule,
            "Wallpaper": wallpaperModule,
            "Settings": settingsModule,
            "Weather": weatherModule,
            "Pin": pinModule,
            "Trash": trashModule
        })

        Component {
            id: launcherModule
            LauncherButton {
                size: Math.round(dockWindow.cfgIconSize * 0.9 * dockWindow.dockScale)
                onClicked: Apps.openLauncher()
            }
        }
        Component {
            id: mediaModule
            DockMedia { dockScale: dockWindow.dockScale; size: dockWindow.cfgIconSize; vertical: !dockWindow.isHorizontal }
        }
        Component {
            id: trayModule
            DockTray { dockScale: dockWindow.dockScale }
        }
        Component {
            id: wallpaperModule
            DockButton {
                symbol: "wallpaper"
                dockScale: dockWindow.dockScale
                size: dockWindow.cfgIconSize * 0.9
                onClicked: Wallpapers.pickerOpen = !Wallpapers.pickerOpen
            }
        }
        Component {
            id: settingsModule
            DockButton {
                symbol: "tune"
                dockScale: dockWindow.dockScale
                size: dockWindow.cfgIconSize * 0.9
                onClicked: SettingsState.toggle()
            }
        }

        Component {
            id: weatherModule
            DockWeather { size: (dockWindow.cfgIconSize + 8) * dockWindow.dockScale; dockScale: dockWindow.dockScale; vertical: !dockWindow.isHorizontal }
        }
        Component {
            id: pinModule
            DockButton {
                symbol: "keep"
                toggled: !dockWindow.hideTrackingEnabled
                dockScale: dockWindow.dockScale
                size: dockWindow.cfgIconSize * 0.9
                onClicked: {
                    const hide = !dockWindow.hideTrackingEnabled;
                    Prefs.dockIntelligentHide = false;
                    Prefs.dockAutoHide = hide;
                }
            }
        }
        Component {
            id: trashModule
            DockButton {
                symbol: "delete"
                dockScale: dockWindow.dockScale
                size: dockWindow.cfgIconSize * 0.9
                onClicked: Quickshell.execDetached(["xdg-open", "trash:///"])
            }
        }

        function handleDrop() {
            var fromIndex = dragFromIndex;
            var toIndex = dragOverIndex;

            if (fromIndex < 0 || fromIndex >= dockItems.length) return;
            if (toIndex < 0) toIndex = 0;
            if (toIndex >= dockItems.length) toIndex = dockItems.length - 1;
            if (fromIndex === toIndex) return;

            var fromItem = dockItems[fromIndex];

            if (fromItem.isPinned) {
                var fromPinnedIdx = -1;
                var toPinnedIdx = -1;
                for (var i = 0; i < pinnedApps.length; i++) {
                    if (pinnedApps[i].appId === fromItem.appId) fromPinnedIdx = i;
                }
                var toItem = dockItems[toIndex];
                if (toItem && toItem.isPinned) {
                    for (var j = 0; j < pinnedApps.length; j++) {
                        if (pinnedApps[j].appId === toItem.appId) toPinnedIdx = j;
                    }
                } else {
                    toPinnedIdx = pinnedApps.length - 1;
                }
                DockState.reorderPinned(fromPinnedIdx, toPinnedIdx);
            } else {
                var insertIdx = pinnedApps.length;
                if (toIndex < dockItems.length) {
                    var target = dockItems[toIndex];
                    if (target.isPinned) {
                        for (var k = 0; k < pinnedApps.length; k++) {
                            if (pinnedApps[k].appId === target.appId) {
                                insertIdx = k;
                                break;
                            }
                        }
                    }
                }
                DockState.pinAppAt(fromItem.appId, insertIdx);
            }
        }

        Component { id: poofComponent; DockPoof {} }
        function spawnPoof(x, y, iconSource) {
            if (!Prefs.dockPoof) return;
            var size = cfgIconSize * dockScale;
            var item = poofComponent.createObject(dockWindow.contentItem, {
                iconSource: iconSource, iconSize: size, z: 100
            });
            if (!item) return;
            item.x = x - item.width / 2;
            item.y = y - item.height / 2;
        }

        MouseArea {
            id: globalMouse
            anchors.fill: parent
            z: -1
            hoverEnabled: true
            onClicked: { dockWindow.contextMenuVisible = false; }
        }

        Item {
            id: inputZone
            readonly property real grow: dockLens.strength > 0 ? dockWindow.lensRoom : 0
            x: dockContent.x - grow
            y: dockContent.y - grow
            width: dockContent.width + grow * 2
            height: dockContent.height + grow * 2
        }

        Rectangle {
            id: dockContent
            x: {
                if (dockWindow.isHorizontal) {
                    if (dockWindow.cfgAlignment === "start") return 8;
                    if (dockWindow.cfgAlignment === "end")   return parent.width - width - 8;
                    return (parent.width - width) / 2;
                }
                return dockWindow.cfgPosition === "right" ? parent.width - width : 0;
            }
            y: {
                if (!dockWindow.isHorizontal) {
                    if (dockWindow.cfgAlignment === "start") return 8;
                    if (dockWindow.cfgAlignment === "end")   return parent.height - height - 8;
                    return (parent.height - height) / 2;
                }
                if (dockWindow.cfgPosition === "top") return 0;
                return parent.height - height; 
            }
            Behavior on x { enabled: dockLens.strength === 0; NumberAnimation { duration: 300; easing.type: Easing.OutQuad } }

            opacity: 0
            scale: 0.82
            property real entryOffset: 60
            transform: Translate {
                x: dockWindow.isHorizontal ? 0 : (dockWindow.cfgPosition === "left" ? -dockContent.entryOffset : dockContent.entryOffset)
                y: dockWindow.isHorizontal ? (dockWindow.cfgPosition === "top" ? -dockContent.entryOffset : dockContent.entryOffset) : 0
            }

            Component.onCompleted: Qt.callLater(function() { dockEnterAnim.start() })

            ParallelAnimation {
                id: dockEnterAnim
                NumberAnimation { target: dockContent; property: "opacity"; from: 0; to: 1; duration: 600; easing.type: Easing.OutCubic }
                NumberAnimation { target: dockContent; property: "scale";   from: 0.82; to: 1; duration: 540; easing.type: Easing.OutBack }
                NumberAnimation { target: dockContent; property: "entryOffset"; to: 0; duration: 540; easing.type: Easing.OutBack }
            }

            implicitWidth: dockRow.implicitWidth + (dockWindow.isHorizontal ? dockWindow.cfgPadding * 2 : dockWindow.cfgPadding) * dockWindow.dockScale
            implicitHeight: dockRow.implicitHeight + (dockWindow.isHorizontal ? dockWindow.cfgPadding : dockWindow.cfgPadding * 2) * dockWindow.dockScale
            radius: Theme.r(23) * dockWindow.dockScale
            readonly property bool plain: !dockWindow.cfgLiquidGlass && dockWindow.cfgShowBackground && !dockWindow.islands
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                z: -1
                visible: dockContent.plain
                radius: dockContent.radius
                color: Qt.alpha(Theme.surfaceContainerLow, Prefs.dockOpacity)
                border.color: Qt.alpha(Theme.outlineVariant, 0.6)
                border.width: dockWindow.cfgShowBorder ? 1 : 0
                layer.enabled: visible
                layer.effect: DockShadow {}
            }

            Loader {
                anchors.fill: parent
                z: -1
                active: dockWindow.cfgLiquidGlass
                sourceComponent: LiquidGlass {
                    screen: dockWindow.screen
                    screenX: dockWindow.windowScreenX + dockContent.x
                    screenY: dockWindow.windowScreenY + dockContent.y
                    radius: dockContent.radius
                    tint: Theme.primary
                    hovered: dockHover.hovered && Prefs.dockGlassDroplet
                    pointerX: dockHover.point.position.x
                    pointerY: dockHover.point.position.y
                    shimmerEnabled: Prefs.dockGlassShimmer
                }
            }

            HoverHandler {
                id: dockHover
                margin: dockLens.strength > 0 ? dockWindow.lensRoom : 0
                function follow() { if (hovered) dockLens.track(dockWindow.isHorizontal ? point.scenePosition.x : point.scenePosition.y); }
                onPointChanged: follow()
                onHoveredChanged: follow()
            }

            Repeater {
                model: dockWindow.islands ? [leftRepeater, dockRepeater, rightRepeater] : []

                Rectangle {
                    required property var modelData
                    readonly property var s: dockWindow.span(modelData)
                    visible: s !== null
                    x: dockWindow.isHorizontal && s ? dockRow.x + s.at - dockWindow.islandPad : 0
                    y: !dockWindow.isHorizontal && s ? dockRow.y + s.at - dockWindow.islandPad : 0
                    width: dockWindow.isHorizontal && s ? s.len + dockWindow.islandPad * 2 : dockContent.width
                    height: !dockWindow.isHorizontal && s ? s.len + dockWindow.islandPad * 2 : dockContent.height
                    radius: Theme.r(26) * dockWindow.dockScale
                    color: Qt.alpha(Theme.surfaceContainerLow, Prefs.dockOpacity)
                    layer.enabled: visible
                    layer.effect: DockShadow {}
                    border.color: Qt.alpha(Theme.outlineVariant, 0.6)
                    border.width: dockWindow.cfgShowBorder ? 1 : 0
                }
            }

            Grid {
                id: dockRow
                columns: dockWindow.isHorizontal ? Math.max(1, children.length) : 1
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter
                anchors.centerIn: parent
                spacing: dockWindow.cfgItemSpacing * dockWindow.dockScale

                Repeater {
                    id: leftRepeater
                    model: DockState.leftModules
                    DockModuleSlot {
                        moduleMap: dockWindow.moduleMap
                        dockScale: dockWindow.dockScale
                        iconSize: dockWindow.cfgIconSize
                    }
                }

                DockSeparator {
                    horizontal: dockWindow.isHorizontal
                    visible: DockState.leftModules.length > 0 && (!dockWindow.islands || dockWindow.anyShown(leftRepeater))
                    spacer: dockWindow.islands ? dockWindow.islandGap : -1
                    dockScale: dockWindow.dockScale
                    iconSize: dockWindow.cfgIconSize
                }

                Repeater {
                    id: dockRepeater
                    model: dockWindow.dockItems

                    DockItem {
                        dockScale: dockWindow.dockScale
                        panel: dockWindow
                        repeater: dockRepeater
                        row: dockRow
                        content: dockContent
                        moduleMap: dockWindow.moduleMap
                    }
                }

                DockSeparator {
                    horizontal: dockWindow.isHorizontal
                    visible: DockState.rightModules.length > 0 && (!dockWindow.islands || dockWindow.anyShown(rightRepeater))
                    spacer: dockWindow.islands ? dockWindow.islandGap : -1
                    dockScale: dockWindow.dockScale
                    iconSize: dockWindow.cfgIconSize
                }

                Repeater {
                    id: rightRepeater
                    model: DockState.rightModules
                    DockModuleSlot {
                        moduleMap: dockWindow.moduleMap
                        dockScale: dockWindow.dockScale
                        iconSize: dockWindow.cfgIconSize
                    }
                }
            }
        }
    }
}
