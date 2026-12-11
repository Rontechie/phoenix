import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: "Add VPN"
    isSubPage: true

    property string vpnType: "openvpn"
    readonly property string filePath: {
        let x = file.text.trim();
        if (x === "~" || x.startsWith("~/")) x = Quickshell.env("HOME") + x.slice(1);
        return x;
    }

    SelectRow {
        first: true
        icon: "vpn_lock"
        text: "Type"
        current: root.vpnType
        options: [
            { label: "OpenVPN (.ovpn)", value: "openvpn" },
            { label: "WireGuard (.conf)", value: "wireguard" }
        ]
        onPicked: v => root.vpnType = v
    }
    RowBase {
        last: true
        icon: "description"
        text: "Config file"
        subtext: "Path to the file. It is imported into NetworkManager with nmcli."
        below: [
            Field {
                id: file
                Layout.fillWidth: true
                placeholder: "~/Downloads/client.ovpn"
            }
        ]
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 14

        Item { Layout.fillWidth: true }
        PillButton {
            icon: "download"
            label: "Import"
            toggled: file.text.trim() !== ""
            enabled: file.text.trim() !== ""
            opacity: enabled ? 1 : 0.5
            onClicked: {
                Net.importVpn(root.vpnType, root.filePath);
                SettingsState.pop();
            }
        }
    }
}
