import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.components
import qs.config
import qs.services
import qs.theme

RowLayout {
    id: root
    spacing: 0

    readonly property real k: Prefs.barFontScale
    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool btOn: btAdapter !== null && btAdapter.enabled
    readonly property bool btConnected: btOn && Bluetooth.devices.values.some(d => d.connected)

    MaterialIcon {
        Layout.alignment: Qt.AlignVCenter
        text: !root.btOn ? "bluetooth_disabled" : root.btConnected ? "bluetooth_connected" : "bluetooth"
        size: 20 * root.k
        fill: 1
        color: root.btOn ? Theme.m3onSurface : Qt.alpha(Theme.m3onSurface, 0.45)
    }
}
