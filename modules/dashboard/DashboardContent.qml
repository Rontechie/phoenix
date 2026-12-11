pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Services.UPower
import qs.config
import qs.services
import qs.theme

Item {
    id: root

    readonly property int cols: 6
    readonly property real unit: 96
    readonly property real gap: 10
    readonly property real padding: 14
    readonly property real colWidth: 128

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery ? (battery.ready && battery.isLaptopBattery) : false

    readonly property var result: pack(Prefs.dashCards || [], hasBattery)
    readonly property int rows: result.rows

    implicitWidth: padding * 2 + cols * colWidth + (cols - 1) * gap
    implicitHeight: padding * 2 + Math.max(1, rows) * unit + Math.max(0, rows - 1) * gap

    Component.onCompleted: SysInfo.load()

    function pack(want, bat) {
        const cards = [];
        const add = (id, w, h) => { if (want.indexOf(id) >= 0) cards.push({ id: id, w: w, h: h }); };
        add("calendar", 3, 3);
        add("clock", 3, 1);
        add("user", bat && want.indexOf("battery") >= 0 ? 2 : 3, 1);
        if (bat) add("battery", 1, 1);
        add("cpu", 1, 1);
        add("memory", 1, 1);
        add("disk", 1, 1);
        add("media", 6, 1);

        const occ = [];
        const items = [];
        let rows = 0;
        const taken = (r, c) => occ[r] !== undefined && occ[r][c] === true;
        for (const card of cards) {
            let placed = false;
            for (let r = 0; !placed; r++) {
                for (let c = 0; c + card.w <= 6 && !placed; c++) {
                    let free = true;
                    for (let dr = 0; dr < card.h && free; dr++)
                        for (let dc = 0; dc < card.w && free; dc++)
                            if (taken(r + dr, c + dc)) free = false;
                    if (!free) continue;
                    for (let dr = 0; dr < card.h; dr++) {
                        if (occ[r + dr] === undefined) occ[r + dr] = [];
                        for (let dc = 0; dc < card.w; dc++) occ[r + dr][c + dc] = true;
                    }
                    items.push({ id: card.id, x: c, y: r, w: card.w, h: card.h });
                    rows = Math.max(rows, r + card.h);
                    placed = true;
                }
            }
        }
        return { items: items, rows: rows };
    }

    function timeText(seconds) {
        if (!seconds || seconds <= 0) return "";
        const h = Math.floor(seconds / 3600);
        const m = Math.floor((seconds % 3600) / 60);
        return h > 0 ? h + "h " + m + "m" : m + "m";
    }

    Component { id: calendarC; CalendarCard {} }
    Component { id: clockC; ClockCard {} }
    Component { id: userC; UserCard {} }
    Component { id: mediaC; MediaCard {} }
    Component {
        id: cpuC
        StatCard {
            icon: "memory"; label: "CPU"
            value: SystemStats.cpu; history: DashboardState.cpuHist
            warn: 60; critical: 80
        }
    }
    Component {
        id: memoryC
        StatCard {
            icon: "developer_board"; label: "Memory"
            value: SystemStats.mem; history: DashboardState.memHist
            warn: 75; critical: 90
        }
    }
    Component {
        id: diskC
        StatCard {
            icon: "hard_drive"; label: "Disk"
            value: SystemStats.disk; history: DashboardState.diskHist
            warn: 85; critical: 95
        }
    }
    Component {
        id: batteryC
        StatCard {
            readonly property bool charging: root.battery ? (root.battery.state === UPowerDeviceState.Charging || root.battery.state === UPowerDeviceState.FullyCharged) : false
            icon: charging ? "bolt" : "battery_full"
            label: charging ? "Charging" : "Battery"
            sub: root.timeText(root.battery ? (charging ? root.battery.timeToFull : root.battery.timeToEmpty) : 0)
            value: root.battery ? root.battery.percentage * 100 : 0
            lowIsBad: true
            warn: 30; critical: 15
        }
    }

    function componentFor(id) {
        switch (id) {
        case "calendar": return calendarC;
        case "clock": return clockC;
        case "user": return userC;
        case "media": return mediaC;
        case "cpu": return cpuC;
        case "memory": return memoryC;
        case "disk": return diskC;
        case "battery": return batteryC;
        }
        return null;
    }

    readonly property real cellW: (width - padding * 2 - (cols - 1) * gap) / cols

    Repeater {
        model: root.result.items

        Loader {
            id: slot
            required property var modelData
            required property int index

            property real appear: 0
            Behavior on appear {
                SpringAnimation { spring: 3.6; damping: 0.22; epsilon: 0.002 }
            }
            opacity: Math.max(0, Math.min(1, appear * 2))
            scale: 0.8 + 0.2 * appear
            transformOrigin: Item.Center

            x: root.padding + modelData.x * (root.cellW + root.gap)
            y: root.padding + modelData.y * (root.unit + root.gap)
            width: modelData.w * root.cellW + (modelData.w - 1) * root.gap
            height: modelData.h * root.unit + (modelData.h - 1) * root.gap
            sourceComponent: root.componentFor(modelData.id)

            SequentialAnimation {
                running: true
                PauseAnimation { duration: 90 + slot.index * 55 }
                ScriptAction { script: slot.appear = 1 }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: root.result.items.length === 0
        text: "No cards. Turn some on in Settings > Panels > Dashboard"
        font.family: Theme.fontBody
        font.pixelSize: 14
        color: Theme.m3onSurfaceVariant
    }
}
