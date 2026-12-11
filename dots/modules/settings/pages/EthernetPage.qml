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
    title: SettingsState.selEth
    isSubPage: true

    readonly property var dev: Net.devices.find(d => d.device === SettingsState.selEth) ?? null
    readonly property bool connected: dev !== null && dev.state === "connected"

    Component.onCompleted: { Net.watching++; Net.loadDetails(SettingsState.selEth); }
    Component.onDestruction: { Net.watching--; Net.detailDevice = ""; }

    Banner { text: Net.error }

    InfoRow { first: true; icon: "settings_ethernet"; text: "Status"; value: root.dev ? root.dev.state : "Unavailable" }
    InfoRow { visible: root.connected; text: "Connection"; value: root.dev ? root.dev.connection : "" }
    InfoRow { visible: root.connected && Net.detail.ip !== undefined; text: "IP address"; value: Net.detail.ip ?? "" }
    InfoRow { visible: root.connected && Net.detail.gateway !== undefined; text: "Gateway"; value: Net.detail.gateway ?? "" }
    InfoRow { visible: root.connected && (Net.detail.dns ?? []).length > 0; text: "DNS"; value: (Net.detail.dns ?? []).join(", ") }
    InfoRow { visible: Net.detail.mac !== undefined; text: "MAC address"; value: Net.detail.mac ?? "" }
    InfoRow { last: true; visible: Net.detail.mtu !== undefined; text: "MTU"; value: Net.detail.mtu ?? "" }

    RowBase {
        first: true
        last: true
        Layout.topMargin: 14
        clickable: true
        disabled: Net.busy || root.dev === null
        icon: root.connected ? "link_off" : "link"
        text: root.connected ? "Disconnect" : "Connect"
        onClicked: root.connected ? Net.ethDown(SettingsState.selEth) : Net.ethUp(SettingsState.selEth)
    }
}
