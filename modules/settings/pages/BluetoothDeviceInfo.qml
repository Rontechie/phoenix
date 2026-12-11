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
    isSubPage: true
    title: dev ? (dev.name || dev.address) : "Device"

    readonly property var dev: Bluetooth.devices.values.find(d => d.address === SettingsState.selBt) ?? null

    Empty {
        visible: root.dev === null
        icon: "bluetooth_disabled"
        text: "Device not found"
    }

    InfoRow { visible: root.dev !== null; first: true; icon: "bluetooth"; text: "Status"; value: root.dev ? (root.dev.connected ? "Connected" : (root.dev.paired ? "Paired" : "Not paired")) : "" }
    InfoRow { visible: root.dev !== null; text: "Address"; value: root.dev ? root.dev.address : "" }
    InfoRow { visible: root.dev !== null && root.dev.batteryAvailable; text: "Battery"; value: root.dev && root.dev.batteryAvailable ? Math.round(root.dev.battery * 100) + "%" : "" }
    ToggleRow {
        visible: root.dev !== null
        last: true
        icon: "verified_user"
        text: "Trusted"
        subtext: "Allow this device to connect on its own"
        checked: root.dev ? root.dev.trusted : false
        onToggled: v => { if (root.dev) root.dev.trusted = v; }
    }

    RowBase {
        visible: root.dev !== null
        first: true
        last: !forget.visible
        Layout.topMargin: 14
        clickable: true
        icon: root.dev && root.dev.connected ? "link_off" : "link"
        text: root.dev && root.dev.connected ? "Disconnect" : "Connect"
        onClicked: { if (root.dev) root.dev.connected ? root.dev.disconnect() : root.dev.connect(); }
    }
    RowBase {
        id: forget
        visible: root.dev !== null && root.dev.paired
        last: true
        clickable: true
        icon: "delete"
        text: "Forget device"
        subtext: "Remove the pairing"
        onClicked: {
            if (root.dev) root.dev.forget();
            SettingsState.pop();
        }
    }
}
