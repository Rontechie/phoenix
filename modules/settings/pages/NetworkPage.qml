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
    title: "Network"

    property string askSsid: ""

    function sigIcon(s: int): string { return s > 66 ? "wifi" : (s > 33 ? "wifi_2_bar" : "wifi_1_bar"); }

    Component.onCompleted: { Net.watching++; Net.refresh(); }
    Component.onDestruction: Net.watching--

    Banner { text: Net.error }

    ToggleRow {
        first: true
        last: true
        icon: Net.wifiEnabled ? "wifi" : "wifi_off"
        text: "Wi-Fi"
        subtext: !Net.wifiDevice ? "No Wi-Fi adapter found"
            : !Net.wifiEnabled ? "Off"
            : Net.activeWifi ? "Connected to " + Net.activeWifi.ssid : "Not connected"
        disabled: Net.wifiDevice === null || Net.busy
        checked: Net.wifiEnabled
        onToggled: v => Net.setWifi(v)
    }

    SectionHeader { visible: Net.wifiEnabled && Net.activeWifi !== null; text: "Connected" }
    NavRow {
        visible: Net.wifiEnabled && Net.activeWifi !== null
        first: true
        last: true
        selected: true
        icon: Net.activeWifi ? root.sigIcon(Net.activeWifi.signal) : "wifi"
        text: Net.activeWifi ? Net.activeWifi.ssid : ""
        subtext: Net.activeWifi ? (Net.isSecured(Net.activeWifi) ? Net.activeWifi.security : "Open") + " · " + Net.activeWifi.signal + "%" : ""
        onClicked: {
            SettingsState.selNet = Net.activeWifi.ssid;
            SettingsState.push("NetworkDetailPage");
        }
    }

    SectionHeader { visible: Net.wifiEnabled; text: "Available networks" }

    RowBase {
        visible: root.askSsid !== ""
        first: true
        last: true
        Layout.bottomMargin: 6
        icon: "lock"
        text: "Password for " + root.askSsid
        onVisibleChanged: if (visible) pw.focusField()

        below: [
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Field {
                    id: pw
                    Layout.fillWidth: true
                    password: true
                    placeholder: "Network password"
                    onAccepted: v => {
                        Net.connect(root.askSsid, v);
                        root.askSsid = "";
                        pw.text = "";
                    }
                }
                PillButton {
                    icon: "check"
                    size: 44
                    toggled: pw.text !== ""
                    onClicked: {
                        Net.connect(root.askSsid, pw.text);
                        root.askSsid = "";
                        pw.text = "";
                    }
                }
                PillButton {
                    icon: "close"
                    size: 44
                    onClicked: { root.askSsid = ""; pw.text = ""; }
                }
            }
        ]
    }

    Repeater {
        id: avail
        model: Net.wifiEnabled ? Net.networks.filter(n => !n.active) : []

        RowBase {
            required property var modelData
            required property int index
            first: index === 0
            last: index === avail.count - 1
            clickable: true
            disabled: Net.busy
            icon: root.sigIcon(modelData.signal)
            text: modelData.ssid
            subtext: (Net.isSecured(modelData) ? modelData.security : "Open") + (Net.isSaved(modelData.ssid) ? " · Saved" : "")
            onClicked: {
                if (!Net.isSecured(modelData) || Net.isSaved(modelData.ssid)) Net.connect(modelData.ssid, "");
                else root.askSsid = modelData.ssid;
            }

            MaterialIcon {
                visible: Net.isSecured(modelData)
                text: "lock"
                size: 18
                color: Theme.m3onSurfaceVariant
            }
        }
    }

    Empty {
        visible: Net.wifiEnabled && avail.count === 0
        icon: "wifi_find"
        text: Net.scanning ? "Scanning…" : "No other networks in range"
    }

    RowBase {
        visible: Net.wifiEnabled
        Layout.topMargin: 8
        first: true
        last: true
        clickable: true
        icon: "refresh"
        text: "Scan again"
        subtext: Net.scanning ? "Scanning…" : "Look for networks now"
        onClicked: Net.rescan()
    }

    SectionHeader { text: "Manage" }
    NavRow {
        first: true
        icon: "bookmark"
        text: "Saved networks"
        value: Net.savedWifi.length > 0 ? String(Net.savedWifi.length) : ""
        onClicked: SettingsState.push("SavedNetworks")
    }
    NavRow {
        last: true
        icon: "add"
        text: "Add network"
        subtext: "Hidden or manually entered network"
        onClicked: SettingsState.push("AddNetworkPage")
    }

    SectionHeader { visible: Net.ethernet.length > 0; text: "Ethernet" }
    Repeater {
        id: eth
        model: Net.ethernet

        NavRow {
            required property var modelData
            required property int index
            first: index === 0
            last: index === eth.count - 1
            icon: "settings_ethernet"
            text: modelData.device
            subtext: modelData.state === "connected" ? "Connected · " + modelData.connection : modelData.state
            selected: modelData.state === "connected"
            onClicked: {
                SettingsState.selEth = modelData.device;
                SettingsState.push("EthernetPage");
            }
        }
    }

    SectionHeader { text: "VPN" }
    Repeater {
        id: vpn
        model: Net.vpns

        ToggleRow {
            required property var modelData
            required property int index
            first: index === 0
            icon: "vpn_key"
            text: modelData.name
            subtext: modelData.type
            disabled: Net.busy
            checked: modelData.device !== ""
            onToggled: v => v ? Net.vpnUp(modelData.name) : Net.vpnDown(modelData.name)
        }
    }
    NavRow {
        first: vpn.count === 0
        last: true
        icon: "add"
        text: "Add VPN"
        subtext: "Import an OpenVPN or WireGuard config"
        onClicked: SettingsState.push("AddVpnPage")
    }
}
