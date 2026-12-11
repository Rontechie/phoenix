import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

import Quickshell.Bluetooth

PageBase {
    id: root
    title: "Connected devices"

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices.values
    readonly property var known: devices.filter(d => d.paired || d.connected)

    function devIcon(name: string): string {
        const n = (name || "").toLowerCase();
        if (n.indexOf("head") >= 0) return "headphones";
        if (n.indexOf("keyboard") >= 0) return "keyboard";
        if (n.indexOf("mouse") >= 0) return "mouse";
        if (n.indexOf("phone") >= 0) return "smartphone";
        if (n.indexOf("gamepad") >= 0 || n.indexOf("joystick") >= 0) return "sports_esports";
        if (n.indexOf("computer") >= 0 || n.indexOf("laptop") >= 0) return "computer";
        if (n.indexOf("speaker") >= 0 || n.indexOf("audio") >= 0) return "speaker";
        return "bluetooth";
    }

    Empty {
        visible: root.adapter === null
        icon: "bluetooth_disabled"
        text: "No Bluetooth adapter"
        subtext: "Is bluetoothd running?"
    }

    ToggleRow {
        visible: root.adapter !== null
        first: true
        last: true
        icon: root.adapter && root.adapter.enabled ? "bluetooth" : "bluetooth_disabled"
        text: "Bluetooth"
        subtext: !root.adapter ? "" : !root.adapter.enabled ? "Off" : root.known.filter(d => d.connected).length + " connected"
        checked: root.adapter ? root.adapter.enabled : false
        onToggled: v => { if (root.adapter) root.adapter.enabled = v; }
    }

    SectionHeader { visible: root.adapter !== null && root.adapter.enabled; text: "Your devices" }

    Repeater {
        id: list
        model: root.adapter && root.adapter.enabled ? root.known : []

        RowBase {
            required property var modelData
            required property int index
            first: index === 0
            last: index === list.count - 1
            clickable: true
            selected: modelData.connected
            icon: root.devIcon(modelData.icon)
            text: modelData.name || modelData.address
            subtext: modelData.connected ? "Connected" : "Paired"
            onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()

            Body {
                visible: modelData.batteryAvailable
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(modelData.battery * 100) + "%"
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
            }
            PillButton {
                icon: "info"
                size: 40
                onClicked: {
                    SettingsState.selBt = modelData.address;
                    SettingsState.push("BluetoothDeviceInfo");
                }
            }
        }
    }

    Empty {
        visible: root.adapter !== null && root.adapter.enabled && list.count === 0
        icon: "devices_other"
        text: "No paired devices"
    }

    NavRow {
        visible: root.adapter !== null && root.adapter.enabled
        Layout.topMargin: 14
        first: true
        last: true
        icon: "bluetooth_searching"
        text: "Pair new device"
        subtext: "Search for nearby devices"
        onClicked: SettingsState.push("BluetoothPairing")
    }
}
