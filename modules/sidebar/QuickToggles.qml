pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services
import qs.theme

Item {
    id: root
    property int columns: 5
    property real spacing: 6
    readonly property real cellH: 56
    readonly property bool editing: SidebarState.editToggles

    readonly property var allTypes: ["network", "bluetooth", "idleInhibitor", "mic", "audio", "nightLight",
        "darkMode", "notifications", "gameMode", "powerProfile", "colorPicker"]
    readonly property var defaultLayout: [
        { type: "network", size: 2 },
        { type: "bluetooth", size: 2 },
        { type: "idleInhibitor", size: 1 },
        { type: "mic", size: 1 },
        { type: "audio", size: 2 },
        { type: "nightLight", size: 2 },
        { type: "darkMode", size: 1 },
        { type: "notifications", size: 1 },
        { type: "gameMode", size: 1 },
        { type: "powerProfile", size: 1 },
        { type: "colorPicker", size: 1 }
    ]

    readonly property var saved: {
        const out = [];
        const seen = {};
        const src = Prefs.quickToggles;
        for (let i = 0; i < src.length; i++) {
            const it = src[i];
            if (!it || allTypes.indexOf(it.type) < 0 || seen[it.type]) continue;
            seen[it.type] = true;
            out.push({ type: it.type, size: it.size > 1 ? 2 : 1 });
        }
        return out;
    }
    property var work: null
    readonly property var cur: work !== null ? work : saved
    readonly property var usedTypes: saved.map(i => i.type).sort()
    readonly property var unused: allTypes.filter(t => !saved.some(i => i.type === t))

    readonly property real cellW: Math.max(1, (width - spacing * (columns - 1)) / columns)
    readonly property var placed: {
        const items = [];
        const map = {};
        let row = 0;
        let used = 0;
        for (let i = 0; i < cur.length; i++) {
            const sz = Math.min(cur[i].size, columns);
            if (used + sz > columns) {
                row++;
                used = 0;
            }
            const e = {
                type: cur[i].type,
                size: sz,
                x: used * (cellW + spacing),
                y: row * (cellH + spacing),
                w: cellW * sz + spacing * (sz - 1)
            };
            items.push(e);
            map[e.type] = e;
            used += sz;
        }
        return { items: items, map: map, rows: items.length > 0 ? row + 1 : 0 };
    }
    readonly property real gridH: placed.rows > 0 ? placed.rows * cellH + (placed.rows - 1) * spacing : 0
    implicitHeight: gridH

    function commit(list: var): void {
        Prefs.quickToggles = list.map(i => ({ type: i.type, size: i.size }));
    }
    function remove(type: string): void { commit(saved.filter(i => i.type !== type)); }
    function add(type: string): void { commit(saved.concat([{ type: type, size: 1 }])); }
    function resize(type: string): void {
        commit(saved.map(i => i.type === type ? { type: i.type, size: i.size > 1 ? 1 : 2 } : i));
    }
    function resetLayout(): void { commit(defaultLayout); }

    property string dragType: ""
    property real dragX: 0
    property real dragY: 0
    function dragStart(type: string): void {
        work = saved.slice();
        dragType = type;
    }
    function dragMove(px: real, py: real): void {
        dragX = px;
        dragY = py;
        if (work === null) return;
        let target = "";
        for (const e of placed.items) {
            if (e.type === dragType) continue;
            if (px >= e.x && px <= e.x + e.w && py >= e.y && py <= e.y + cellH) {
                target = e.type;
                break;
            }
        }
        const me = work.find(i => i.type === dragType);
        const list = work.filter(i => i.type !== dragType);
        if (target !== "") {
            const from = work.findIndex(i => i.type === dragType);
            const to = work.findIndex(i => i.type === target);
            let idx = list.findIndex(i => i.type === target);
            if (from < to) idx++;
            list.splice(idx, 0, me);
        } else if (py > gridH) {
            list.push(me);
        } else {
            return;
        }
        work = list;
    }
    function dragEnd(): void {
        if (work !== null) commit(work);
        work = null;
        dragType = "";
    }

    property real wiggle: 0
    SequentialAnimation on wiggle {
        running: root.editing && root.dragType === ""
        loops: Animation.Infinite
        NumberAnimation { to: -1.1; duration: 150; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1.1; duration: 300; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: 150; easing.type: Easing.InOutSine }
    }

    readonly property var bt: Bluetooth.defaultAdapter
    readonly property var btConnected: Bluetooth.devices.values.filter(d => d.connected)
    readonly property bool hasEthernet: Net.ethernet.some(d => d.state === "connected")

    function profileName(): string {
        switch (PowerProfiles.profile) {
        case PowerProfile.PowerSaver: return "Power saver";
        case PowerProfile.Performance: return "Performance";
        default: return "Balanced";
        }
    }
    function cycleProfile(): void {
        if (PowerProfiles.hasPerformanceProfile) {
            if (PowerProfiles.profile === PowerProfile.PowerSaver) PowerProfiles.profile = PowerProfile.Balanced;
            else if (PowerProfiles.profile === PowerProfile.Balanced) PowerProfiles.profile = PowerProfile.Performance;
            else PowerProfiles.profile = PowerProfile.PowerSaver;
        } else {
            PowerProfiles.profile = PowerProfiles.profile === PowerProfile.Balanced ? PowerProfile.PowerSaver : PowerProfile.Balanced;
        }
    }

    readonly property var defs: ({
        network: {
            name: "Internet",
            status: Net.activeWifi ? Net.activeWifi.ssid : (hasEthernet ? "Ethernet" : (Net.wifiEnabled ? "Not connected" : "Off")),
            icon: !Net.wifiEnabled && hasEthernet ? "lan" : (Net.wifiEnabled ? (Net.activeWifi ? "wifi" : "wifi_find") : "wifi_off"),
            toggled: Net.wifiEnabled,
            hasMenu: true,
            available: true,
            action: () => Net.setWifi(!Net.wifiEnabled),
            menu: () => SidebarState.openDialog("wifi")
        },
        bluetooth: {
            name: "Bluetooth",
            status: btConnected.length > 0 ? btConnected[0].name + (btConnected.length > 1 ? " +" + (btConnected.length - 1) : "") : "Not connected",
            icon: btConnected.length > 0 ? "bluetooth_connected" : (bt && bt.enabled ? "bluetooth" : "bluetooth_disabled"),
            toggled: bt ? bt.enabled : false,
            hasMenu: true,
            available: bt !== null,
            action: () => { if (bt) bt.enabled = !bt.enabled; },
            menu: () => SidebarState.openDialog("bluetooth")
        },
        idleInhibitor: {
            name: "Keep awake",
            status: Quick.idleInhibited ? "On" : "Off",
            icon: "coffee",
            toggled: Quick.idleInhibited,
            hasMenu: false,
            available: true,
            action: () => Quick.toggleIdle(),
            menu: () => {}
        },
        mic: {
            name: "Audio input",
            status: Audio.source && Audio.source.audio && Audio.source.audio.muted ? "Muted" : "Enabled",
            icon: Audio.source && Audio.source.audio && Audio.source.audio.muted ? "mic_off" : "mic",
            toggled: !(Audio.source && Audio.source.audio && Audio.source.audio.muted),
            hasMenu: true,
            available: Audio.source !== null,
            action: () => Audio.setMuted(Audio.source, !(Audio.source && Audio.source.audio && Audio.source.audio.muted)),
            menu: () => SidebarState.openDialog("volumeIn")
        },
        audio: {
            name: "Audio output",
            status: Audio.sink && Audio.sink.audio && Audio.sink.audio.muted ? "Muted" : "Unmuted",
            icon: Audio.sink && Audio.sink.audio && Audio.sink.audio.muted ? "volume_off" : "volume_up",
            toggled: !(Audio.sink && Audio.sink.audio && Audio.sink.audio.muted),
            hasMenu: true,
            available: Audio.sink !== null,
            action: () => Audio.setMuted(Audio.sink, !(Audio.sink && Audio.sink.audio && Audio.sink.audio.muted)),
            menu: () => SidebarState.openDialog("volumeOut")
        },
        nightLight: {
            name: "Night Light",
            status: (Prefs.nightAuto ? "Auto, " : "") + (Night.active ? "Active" : "Inactive"),
            icon: Prefs.nightAuto ? "night_sight_auto" : "bedtime",
            toggled: Night.active,
            hasMenu: true,
            available: true,
            action: () => Night.toggle(),
            menu: () => SidebarState.openDialog("night")
        },
        darkMode: {
            name: "Dark mode",
            status: Wallpapers.dark ? "Dark" : "Light",
            icon: "contrast",
            toggled: Wallpapers.dark,
            hasMenu: false,
            available: true,
            action: () => Wallpapers.setDark(!Wallpapers.dark),
            menu: () => {}
        },
        notifications: {
            name: "Notifications",
            status: Notifs.silent ? "Silent" : "Show",
            icon: Notifs.silent ? "notifications_paused" : "notifications_active",
            toggled: !Notifs.silent,
            hasMenu: false,
            available: true,
            action: () => { Notifs.silent = !Notifs.silent; },
            menu: () => {}
        },
        gameMode: {
            name: "Game mode",
            status: Quick.gameMode ? "On" : "Off",
            icon: "gamepad",
            toggled: Quick.gameMode,
            hasMenu: false,
            available: true,
            action: () => Quick.toggleGameMode(),
            menu: () => {}
        },
        powerProfile: {
            name: "Power profile",
            status: profileName(),
            icon: PowerProfiles.profile === PowerProfile.PowerSaver ? "energy_savings_leaf" : (PowerProfiles.profile === PowerProfile.Performance ? "local_fire_department" : "airwave"),
            toggled: PowerProfiles.profile !== PowerProfile.Balanced,
            hasMenu: false,
            available: true,
            action: () => cycleProfile(),
            menu: () => {}
        },
        colorPicker: {
            name: "Colour picker",
            status: "",
            icon: "colorize",
            toggled: false,
            hasMenu: false,
            available: true,
            action: () => Quick.pickColor(),
            menu: () => {}
        }
    })


    Flickable {
        id: flick
        anchors.fill: parent
        clip: true
        contentWidth: width
        contentHeight: content.height
        interactive: root.editing && contentHeight > height && root.dragType === ""
        boundsBehavior: Flickable.StopAtBounds

        Item {
            id: content
            width: flick.width
            height: root.editing ? avail.y + avail.height + 8 : root.gridH

            Repeater {
                model: root.usedTypes

                delegate: Item {
                    id: cell
                    required property string modelData
                    readonly property var p: root.placed.map[modelData]
                    readonly property var d: root.defs[modelData]
                    readonly property bool dragging: root.dragType === modelData
                    property real grabX: 0
                    property real grabY: 0

                    x: dragging ? root.dragX - grabX : (p ? p.x : 0)
                    y: dragging ? root.dragY - grabY : (p ? p.y : 0)
                    width: p ? p.w : root.cellW
                    height: root.cellH
                    z: dragging ? 10 : 0
                    scale: dragging ? 1.05 : 1
                    rotation: root.editing && !dragging ? root.wiggle * (modelData.length % 2 === 0 ? 1 : -1) : 0

                    Behavior on x {
                        enabled: !cell.dragging
                        NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                    }
                    Behavior on y {
                        enabled: !cell.dragging
                        NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                    }
                    Behavior on width {
                        NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                    }
                    Behavior on scale {
                        NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                    }
                    Behavior on rotation {
                        NumberAnimation { duration: Theme.durFast }
                    }

                    QuickToggle {
                        anchors.fill: parent
                        editing: root.editing
                        expanded: cell.p ? cell.p.size > 1 : false
                        name: cell.d.name
                        status: cell.d.status
                        icon: cell.d.icon
                        toggled: cell.d.toggled
                        hasMenu: cell.d.hasMenu
                        available: cell.d.available
                        onAction: cell.d.action()
                        onMenu: cell.d.menu()
                    }

                    Item {
                        anchors.fill: parent
                        visible: root.editing

                        MouseArea {
                            id: grab
                            anchors.fill: parent
                            preventStealing: true
                            cursorShape: cell.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                            property bool moved: false
                            property real sx: 0
                            property real sy: 0

                            onPressed: m => {
                                sx = m.x;
                                sy = m.y;
                                moved = false;
                            }
                            onPositionChanged: m => {
                                if (!pressed) return;
                                const g = grab.mapToItem(content, m.x, m.y);
                                if (!moved && Math.abs(m.x - sx) + Math.abs(m.y - sy) > 8) {
                                    moved = true;
                                    cell.grabX = sx;
                                    cell.grabY = sy;
                                    root.dragX = g.x;
                                    root.dragY = g.y;
                                    root.dragStart(cell.modelData);
                                }
                                if (moved) root.dragMove(g.x, g.y);
                            }
                            onReleased: {
                                if (moved) root.dragEnd();
                                moved = false;
                            }
                            onCanceled: {
                                if (moved) root.dragEnd();
                                moved = false;
                            }
                        }

                        Rectangle {
                            width: 22
                            height: 22
                            radius: 11
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 4
                            color: Theme.error
                            MaterialIcon {
                                anchors.centerIn: parent
                                text: "close"
                                size: 14
                                color: Theme.m3onError
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.remove(cell.modelData)
                            }
                        }

                        Rectangle {
                            width: 22
                            height: 22
                            radius: 11
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 4
                            color: Theme.secondaryContainer
                            MaterialIcon {
                                anchors.centerIn: parent
                                text: cell.p && cell.p.size > 1 ? "close_fullscreen" : "open_in_full"
                                size: 13
                                color: Theme.m3onSecondaryContainer
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.resize(cell.modelData)
                            }
                        }
                    }
                }
            }

            Column {
                id: avail
                y: root.gridH + 14
                width: parent.width
                spacing: 10
                opacity: root.editing ? 1 : 0
                visible: opacity > 0
                Behavior on opacity {
                    NumberAnimation { duration: Theme.durFast }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Qt.alpha(Theme.outlineVariant, 0.6)
                }

                Item {
                    width: parent.width
                    height: 34

                    SText {
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Available"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.m3onSurfaceVariant
                    }
                    PillButton {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "restart_alt"
                        label: "Reset"
                        size: 32
                        onClicked: root.resetLayout()
                    }
                }

                Flow {
                    width: parent.width
                    spacing: 6

                    Repeater {
                        model: root.unused

                        delegate: Rectangle {
                            id: chip
                            required property string modelData
                            readonly property var d: root.defs[modelData]
                            height: 40
                            width: chipRow.implicitWidth + 24
                            radius: Theme.r(14)
                            color: chipMouse.pressed ? Theme.pressed : (chipMouse.containsMouse ? Qt.alpha(Theme.primary, 0.2) : Theme.surfaceContainerHighest)

                            Row {
                                id: chipRow
                                anchors.centerIn: parent
                                spacing: 8
                                MaterialIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "add"
                                    size: 18
                                    color: Theme.primary
                                }
                                MaterialIcon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: chip.d.icon
                                    size: 18
                                    color: Theme.m3onSurfaceVariant
                                }
                                SText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: chip.d.name
                                    font.pixelSize: 13
                                }
                            }
                            MouseArea {
                                id: chipMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.add(chip.modelData)
                            }
                        }
                    }
                }

                SText {
                    visible: root.unused.length === 0
                    text: "Every toggle is already on the panel."
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
                SText {
                    width: parent.width
                    text: "Drag to move. The corner badges remove a toggle or switch it between 1 and 2 cells."
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: Theme.m3onSurfaceVariant
                    opacity: 0.8
                }
            }
        }
    }
}
