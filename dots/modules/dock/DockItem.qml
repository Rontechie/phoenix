import QtQuick
import qs.config
import qs.services
import qs.theme

Item {
    id: itemRoot

    required property var modelData
    required property int index
    required property real dockScale
    required property var panel

    Component {
        id: popupGlass
        LiquidGlass {
            readonly property var host: parent ? parent.popupHost : null
            screen: itemRoot.panel.screen
            screenX: host ? host.glassScreenX : 0
            screenY: host ? host.glassScreenY : 0
            radius: host ? host.glassRadius : 12
            refraction: 10
            edgeWidth: 10
            blurRadius: 14
            tint: Theme.background
            tintStrength: 0.45
        }
    }
    required property var repeater
    required property var row
    required property var content
    required property var moduleMap

    readonly property real lensScale: modelData.isModule ? 1 : panel.lens.scaleAt(index)
    readonly property real lensExtra: modelData.isModule ? 0 : panel.lens.extra(index)

    width: (panel.isHorizontal ? lensExtra : 0) + (modelData.isModule
        ? (moduleLoader.item ? Math.max(moduleLoader.item.implicitWidth, moduleLoader.item.width) : panel.cfgIconSize * dockScale)
        : panel.cfgIconSize * dockScale)
    height: (panel.isHorizontal ? 0 : lensExtra) + Math.max((panel.cfgIconSize + 8) * dockScale, moduleLoader.item ? Math.max(moduleLoader.item.implicitHeight, moduleLoader.item.height) : 0)

    Loader {
        id: moduleLoader
        active: itemRoot.modelData.isModule
        sourceComponent: itemRoot.modelData.isModule
            ? (itemRoot.moduleMap[itemRoot.modelData.moduleName] || null)
            : null
        anchors.centerIn: parent
    }

    Item {
        anchors.fill: parent
        visible: !itemRoot.modelData.isModule

        Rectangle {
            visible: itemRoot.panel.shouldShowPinnedSeparator(itemRoot.index)
            width: (itemRoot.panel.isHorizontal ? 3 : itemRoot.panel.cfgIconSize * 0.7) * itemRoot.dockScale
            height: (itemRoot.panel.isHorizontal ? itemRoot.panel.cfgIconSize * 0.7 : 3) * itemRoot.dockScale
            radius: Math.min(width, height) / 2
            color: Theme.outlineVariant
            x: itemRoot.panel.isHorizontal ? -3 : (parent.width - width) / 2
            y: itemRoot.panel.isHorizontal ? (parent.height - height) / 2 : -3
        }

        Rectangle {
            id: dockItem
            anchors.centerIn: parent
            width: itemRoot.panel.cfgIconSize * itemRoot.dockScale
            height: itemRoot.panel.cfgIconSize * itemRoot.dockScale
            radius: Theme.r(itemRoot.panel.cfgIconSize * 0.3) * itemRoot.dockScale
            color: "transparent"

            opacity: itemRoot.panel.isDragging && itemRoot.panel.dragFromIndex === itemRoot.index ? 0.0 : 1.0
            Behavior on opacity { NumberAnimation { duration: 120 } }
            Behavior on color { ColorAnimation { duration: 180 } }

            property real hoverScale: itemMouse.containsMouse && !itemRoot.panel.isDragging && !itemRoot.panel.magnify ? 1.1 : 1.0
            Behavior on hoverScale {
                NumberAnimation { duration: 200; easing.type: Easing.OutBack }
            }

            readonly property url iconSource: applicationIcon.source

            property real bounce: 0          
            property real pulse: 1           
            property real wiggle: 0          
            readonly property real bounceHeight: 16 * itemRoot.dockScale
            property int launchCyclesLeft: 0

            function launchCycleDone(anim) {
                launchCyclesLeft -= 1;
                if (launchCyclesLeft <= 0 || itemRoot.modelData.isRunning) anim.stop();
            }

            SequentialAnimation {
                id: bounceAnim
                loops: Animation.Infinite
                NumberAnimation { target: dockItem; property: "bounce"; to: 1; duration: 230; easing.type: Easing.OutQuad }
                NumberAnimation { target: dockItem; property: "bounce"; to: 0; duration: 230; easing.type: Easing.InQuad }
                ScriptAction { script: dockItem.launchCycleDone(bounceAnim) }
            }

            SequentialAnimation {
                id: pulseAnim
                loops: Animation.Infinite
                NumberAnimation { target: dockItem; property: "pulse"; to: 1.18; duration: 150; easing.type: Easing.OutQuad }
                NumberAnimation { target: dockItem; property: "pulse"; to: 0.94; duration: 150; easing.type: Easing.InOutQuad }
                NumberAnimation { target: dockItem; property: "pulse"; to: 1.0; duration: 160; easing.type: Easing.OutQuad }
                ScriptAction { script: dockItem.launchCycleDone(pulseAnim) }
            }

            SequentialAnimation {
                id: wiggleAnim
                loops: Animation.Infinite
                NumberAnimation { target: dockItem; property: "wiggle"; to: 12; duration: 90; easing.type: Easing.OutSine }
                NumberAnimation { target: dockItem; property: "wiggle"; to: -12; duration: 180; easing.type: Easing.InOutSine }
                NumberAnimation { target: dockItem; property: "wiggle"; to: 6; duration: 120; easing.type: Easing.InOutSine }
                NumberAnimation { target: dockItem; property: "wiggle"; to: 0; duration: 90; easing.type: Easing.OutSine }
                ScriptAction { script: dockItem.launchCycleDone(wiggleAnim) }
            }

            function startBounce() {
                var style = Prefs.dockLaunchStyle;
                if (style === "none") return;
                bounceAnim.stop(); pulseAnim.stop(); wiggleAnim.stop();
                bounce = 0; pulse = 1; wiggle = 0;
                launchCyclesLeft = 4;
                if (style === "pulse") pulseAnim.restart();
                else if (style === "wiggle") wiggleAnim.restart();
                else bounceAnim.restart();
            }

            transform: [
                Scale {
                    readonly property string edge: itemRoot.panel.cfgPosition
                    origin.x: edge === "left" ? 0 : edge === "right" ? dockItem.width : dockItem.width / 2
                    origin.y: edge === "top" ? 0 : edge === "bottom" ? dockItem.height : dockItem.height / 2
                    xScale: dockItem.hoverScale * dockItem.pulse * itemRoot.lensScale
                    yScale: dockItem.hoverScale * dockItem.pulse * itemRoot.lensScale
                },
                Rotation {
                    origin.x: dockItem.width / 2
                    origin.y: dockItem.height / 2
                    angle: dockItem.wiggle
                },
                Translate {
                    readonly property real hop: dockItem.bounce * dockItem.bounceHeight
                    readonly property string edge: itemRoot.panel.cfgPosition
                    x: edge === "left" ? hop : edge === "right" ? -hop : 0
                    y: edge === "top" ? hop : (edge === "left" || edge === "right") ? 0 : -hop
                }
            ]

            Image {
                id: applicationIcon
                anchors.centerIn: parent
                width: (itemRoot.panel.cfgIconSize - 4) * itemRoot.dockScale
                height: (itemRoot.panel.cfgIconSize - 4) * itemRoot.dockScale
                source: {
                    if (!itemRoot.modelData.icon) return "image://icon/application-x-executable";
                    if (itemRoot.modelData.icon.startsWith("/")) return "file://" + itemRoot.modelData.icon;
                    return "image://icon/" + DockState.resolveThemedIconName(itemRoot.modelData.icon);
                }
                sourceSize: itemRoot.panel.magnify ? Qt.size(192, 192) : Qt.size(64, 64)
                fillMode: Image.PreserveAspectFit
                smooth: true
                antialiasing: true
                opacity: itemRoot.panel.isDragging && itemRoot.panel.dragFromIndex === itemRoot.index ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 150 } }
                Image {
                    anchors.fill: parent
                    visible: applicationIcon.status === Image.Error
                    source: visible ? "image://icon/application-x-executable" : ""
                    sourceSize: applicationIcon.sourceSize
                    fillMode: Image.PreserveAspectFit
                }
            }

            DockTooltip {
                anchorItem: dockItem
                panel: itemRoot.panel
                glassComponent: Prefs.dockGlass ? popupGlass : null
                dockPosition: itemRoot.panel.cfgPosition
                label: itemRoot.modelData.name
                dockScale: itemRoot.dockScale
                shown: itemMouse.containsMouse
                    && !(Prefs.dockPreview && itemRoot.modelData.isRunning)
                    && !itemRoot.panel.contextMenuVisible
                    && !itemRoot.panel.isDragging
            }

            Rectangle {
                readonly property int count: {
                    if (!Prefs.dockBadges || itemRoot.modelData.isModule) return 0;
                    const names = [itemRoot.modelData.appId, itemRoot.modelData.name].map(v => String(v || "").toLowerCase());
                    return Notifs.list.filter(n => names.indexOf(String(n.appName || "").toLowerCase()) >= 0).length;
                }
                visible: count > 0
                anchors { right: parent.right; top: parent.top }
                height: 15 * itemRoot.dockScale
                width: Math.max(height, badgeText.implicitWidth + 7 * itemRoot.dockScale)
                radius: height / 2
                color: Theme.error
                z: 2
                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: parent.count > 99 ? "99+" : parent.count
                    color: Theme.m3onError
                    font.family: Theme.fontBody
                    font.pixelSize: 9 * itemRoot.dockScale
                    font.bold: true
                }
            }

            DockPreview {
                id: windowPreview
                anchorItem: dockItem
                dockPosition: itemRoot.panel.cfgPosition
                dockScale: itemRoot.dockScale
                windows: itemRoot.modelData.windows || []
                shown: itemRoot.panel.previewIndex === itemRoot.index && windows.length > 0
                    && !itemRoot.panel.contextMenuVisible && !itemRoot.panel.isDragging
                onDone: itemRoot.panel.previewIndex = -1
            }
            Timer {
                interval: 350
                running: Prefs.dockPreview && itemMouse.containsMouse && itemRoot.modelData.isRunning === true
                    && itemRoot.panel.previewIndex !== itemRoot.index
                onTriggered: itemRoot.panel.previewIndex = itemRoot.index
            }
            Timer {
                interval: 300
                running: itemRoot.panel.previewIndex === itemRoot.index && !itemMouse.containsMouse && !windowPreview.hovered
                onTriggered: itemRoot.panel.previewIndex = -1
            }

            MouseArea {
                id: itemMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: itemRoot.panel.isDragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                preventStealing: true

                property real pressX: 0
                property real pressY: 0
                property bool dragStarted: false

                onPressed: (mouse) => {
                    if (mouse.button === Qt.LeftButton) {
                        pressX = mouse.x;
                        pressY = mouse.y;
                        dragStarted = false;
                    }
                }

                onPositionChanged: (mouse) => {
                    if (!pressed) return;

                    if (itemRoot.panel.isDragging) {
                        var pos = mapToItem(itemRoot.panel.contentItem, mouse.x, mouse.y);
                        itemRoot.panel.dragGlobalX = pos.x;
                        itemRoot.panel.dragGlobalY = pos.y;
                    }

                    if (!dragStarted && (Math.abs(mouse.x - pressX) > 4 || Math.abs(mouse.y - pressY) > 4)) {
                        dragStarted = true;
                        itemRoot.panel.isDragging = true;
                        itemRoot.panel.dragFromIndex = itemRoot.index;
                        itemRoot.panel.contextMenuVisible = false;
                        itemRoot.panel.dragIcon = itemRoot.modelData.icon;

                        var startPos = mapToItem(itemRoot.panel.contentItem, mouse.x, mouse.y);
                        itemRoot.panel.dragGlobalX = startPos.x;
                        itemRoot.panel.dragGlobalY = startPos.y;
                    }

                    if (dragStarted) {
                        var pointer = mapToItem(itemRoot.row, mouse.x, mouse.y);
                        var horizontal = itemRoot.panel.isHorizontal;
                        var coordinate = horizontal ? pointer.x : pointer.y;
                        var nearest = -1;
                        var distance = Infinity;
                        for (var i = 0; i < itemRoot.panel.dockItems.length; i++) {
                            var slot = itemRoot.repeater.itemAt(i);
                            if (!slot) continue;
                            var origin = slot.mapToItem(itemRoot.row, 0, 0);
                            var center = horizontal ? origin.x + slot.width / 2 : origin.y + slot.height / 2;
                            var delta = Math.abs(coordinate - center);
                            if (delta < distance) { distance = delta; nearest = i; }
                        }
                        itemRoot.panel.dragOverIndex = nearest;
                    }
                }

                onReleased: (mouse) => {
                    if (!dragStarted) return;

                    itemRoot.panel.isDragging = false;
                    var globalPos = mapToItem(itemRoot.content, mouse.x, mouse.y);

                    var isOutside = (globalPos.y < -15
                        || globalPos.y > itemRoot.content.height + 15
                        || globalPos.x < -20
                        || globalPos.x > itemRoot.content.width + 20);
                    var wasPinned = itemRoot.modelData.isPinned;
                    var appIdToDelete = itemRoot.modelData.appId;

                    if (isOutside) {
                        if (wasPinned) DockState.unpinApp(appIdToDelete);
                    } else {
                        itemRoot.panel.handleDrop();
                    }

                    itemRoot.panel.dragFromIndex = -1;
                    itemRoot.panel.dragOverIndex = -1;
                    itemRoot.panel.dragIcon = "";
                    dragStarted = false;
                }

                onClicked: (mouse) => {
                    if (dragStarted) return;
                    if (mouse.button === Qt.RightButton) {
                        itemRoot.panel.contextMenuIndex = itemRoot.index;
                        itemRoot.panel.contextMenuVisible = true;
                        return;
                    }

                    itemRoot.panel.contextMenuVisible = false;

                    if (itemRoot.modelData.isRunning && itemRoot.modelData.windows && itemRoot.modelData.windows.length > 0) {
                        DockState.focusItem(itemRoot.modelData);
                    } else {
                        DockState.launchApp(itemRoot.modelData.cmd);
                        dockItem.startBounce();
                    }
                }
            }
        }

        Grid {
            id: marks
            readonly property string edge: itemRoot.panel.cfgPosition
            readonly property var wins: itemRoot.modelData.windows || []
            readonly property bool single: itemRoot.panel.cfgIndicator === "line"
            readonly property bool side: edge === "left" || edge === "right"
            visible: itemRoot.modelData.isRunning === true
            columns: side ? 1 : 3
            spacing: 3 * itemRoot.dockScale
            x: edge === "left" ? -5 * itemRoot.dockScale : edge === "right" ? parent.width + 5 * itemRoot.dockScale - width : (parent.width - width) / 2
            y: edge === "top" ? -1 : edge === "bottom" ? parent.height - height + 1 : (parent.height - height) / 2

            Repeater {
                model: marks.single ? 1 : Math.min(marks.wins.length, 3)

                Rectangle {
                    required property int index
                    readonly property bool focused: marks.single
                        ? marks.wins.some(w => w.activated)
                        : marks.wins[index] !== undefined && marks.wins[index].activated
                    readonly property real len: (marks.single ? itemRoot.panel.cfgIconSize * 0.55 : focused ? 14 : 7) * itemRoot.dockScale
                    width: marks.side ? 4 * itemRoot.dockScale : len
                    height: marks.side ? len : 4 * itemRoot.dockScale
                    radius: 2 * itemRoot.dockScale
                    color: focused ? Theme.primary : Qt.alpha(Theme.m3onSurface, 0.4)
                    Behavior on width { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutBack } }
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                }
            }
        }

        DockContextMenu {
            anchorItem: dockItem
            panel: itemRoot.panel
            glassComponent: Prefs.dockGlass ? popupGlass : null
            dockPosition: itemRoot.panel.cfgPosition
            modelData: itemRoot.modelData
            dockScale: itemRoot.dockScale
            shown: itemRoot.panel.contextMenuVisible
                && itemRoot.panel.contextMenuIndex === itemRoot.index
            onCloseRequested: itemRoot.panel.contextMenuVisible = false
        }
    }

    Rectangle {
        visible: itemRoot.panel.isDragging
            && itemRoot.panel.dragOverIndex === itemRoot.index
            && itemRoot.panel.dragFromIndex !== itemRoot.index

        property bool horizontal: itemRoot.panel.isHorizontal
        property bool afterSource: itemRoot.panel.dragOverIndex > itemRoot.panel.dragFromIndex
        width: horizontal ? 2 * itemRoot.dockScale : itemRoot.width
        height: horizontal ? itemRoot.height : 2 * itemRoot.dockScale
        radius: 1 * itemRoot.dockScale
        color: Theme.primary
        x: horizontal ? (afterSource ? parent.width + 2 : -4) : (parent.width - width) / 2
        y: horizontal ? (parent.height - height) / 2 : (afterSource ? parent.height + 2 : -4)

        z: 50

        Rectangle {
            anchors.centerIn: parent
            width: parent.width + 5 * itemRoot.dockScale
            height: parent.height + 5 * itemRoot.dockScale
            radius: 3.5
            color: Qt.alpha(Theme.primary, 0.2)
            z: -1
        }
    }
}
