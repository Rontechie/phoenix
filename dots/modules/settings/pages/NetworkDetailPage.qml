import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: SettingsState.selNet
    isSubPage: true

    readonly property var net: Net.networks.find(n => n.ssid === SettingsState.selNet) ?? null
    readonly property bool connected: net !== null && net.active
    readonly property bool known: Net.isSaved(SettingsState.selNet)

    Component.onCompleted: {
        Net.watching++;
        if (Net.wifiDevice) Net.loadDetails(Net.wifiDevice.device);
    }
    Component.onDestruction: { Net.watching--; Net.detailDevice = ""; }

    Banner { text: Net.error }

    InfoRow {
        first: true
        icon: root.connected ? "wifi" : "wifi_off"
        text: "Status"
        value: root.connected ? "Connected" : (root.net ? "In range" : "Out of range")
    }
    InfoRow { visible: root.net !== null; text: "Signal"; value: root.net ? root.net.signal + "%" : "" }
    InfoRow { visible: root.net !== null; text: "Security"; value: root.net ? (Net.isSecured(root.net) ? root.net.security : "Open") : "" }
    InfoRow { visible: root.connected && Net.detail.ip !== undefined; text: "IP address"; value: Net.detail.ip ?? "" }
    InfoRow { visible: root.connected && Net.detail.gateway !== undefined; text: "Gateway"; value: Net.detail.gateway ?? "" }
    InfoRow { visible: root.connected && (Net.detail.dns ?? []).length > 0; text: "DNS"; value: (Net.detail.dns ?? []).join(", ") }
    InfoRow { visible: root.connected && Net.detail.mac !== undefined; text: "MAC address"; value: Net.detail.mac ?? "" }
    InfoRow { last: true; text: "Saved"; value: root.known ? "Yes" : "No" }

    SectionHeader { text: "Actions" }

    RowBase {
        first: true
        last: !forgetRow.visible
        clickable: true
        disabled: Net.busy
        icon: root.connected ? "wifi_off" : "wifi"
        text: root.connected ? "Disconnect" : "Connect"
        onClicked: {
            if (root.connected) Net.disconnectWifi();
            else Net.connect(SettingsState.selNet, "");
        }
    }
    RowBase {
        id: forgetRow
        visible: root.known
        last: true
        clickable: true
        disabled: Net.busy
        icon: "delete"
        text: "Forget network"
        subtext: "Remove the saved password and settings"
        onClicked: {
            Net.forget(SettingsState.selNet);
            SettingsState.pop();
        }
    }
}
