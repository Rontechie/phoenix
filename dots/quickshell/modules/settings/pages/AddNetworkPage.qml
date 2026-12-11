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
    title: "Add network"
    isSubPage: true

    property bool hidden: false
    property bool secured: true
    readonly property bool ready: ssid.text.trim() !== "" && (!secured || pass.text !== "")

    RowBase {
        first: true
        icon: "wifi"
        text: "Network name"
        below: [
            Field {
                id: ssid
                Layout.fillWidth: true
                placeholder: "SSID"
            }
        ]
    }
    ToggleRow {
        icon: "lock"
        text: "Secured"
        subtext: "Needs a password (WPA/WPA2/WPA3)"
        checked: root.secured
        onToggled: v => root.secured = v
    }
    RowBase {
        visible: root.secured
        icon: "key"
        text: "Password"
        below: [
            Field {
                id: pass
                Layout.fillWidth: true
                password: true
                placeholder: "Password"
            }
        ]
    }
    ToggleRow {
        last: true
        icon: "visibility_off"
        text: "Hidden network"
        subtext: "The network does not broadcast its name"
        checked: root.hidden
        onToggled: v => root.hidden = v
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 14

        Item { Layout.fillWidth: true }
        PillButton {
            icon: "wifi"
            label: "Connect"
            toggled: root.ready
            enabled: root.ready
            opacity: enabled ? 1 : 0.5
            onClicked: {
                const pw = root.secured ? pass.text : "";
                if (root.hidden) Net.connectHidden(ssid.text.trim(), pw);
                else Net.connect(ssid.text.trim(), pw);
                SettingsState.pop();
            }
        }
    }
}
