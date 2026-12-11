import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme

HoverBody {
    id: popup

    readonly property bool onWifi: WifiInfo.connected
    readonly property bool onLan: Net.ethernet.some(d => d.state === "connected")
    readonly property int signal: onWifi ? WifiInfo.signalPct : 0
    readonly property int bars: signal >= 75 ? 4 : signal >= 50 ? 3 : signal >= 25 ? 2 : signal > 0 ? 1 : 0
    readonly property string quality: signal >= 75 ? "Excellent" : signal >= 50 ? "Good" : signal >= 25 ? "Fair" : "Weak"
    readonly property bool wifi6: WifiInfo.generation >= 6

    wantWidth: 300
    cardHeight: body.implicitHeight + 32

    onOpened: { WifiInfo.watching++; WifiInfo.refresh(); }
    onClosed: WifiInfo.watching--
    Component.onDestruction: if (active) WifiInfo.watching--

    Rectangle {
        visible: !popup.notch
        anchors.fill: parent
        radius: Theme.r(26)
        color: popup.cardFill
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.8)
    }

    ColumnLayout {
        id: body
        x: 16
        y: 16
        width: popup.cardWidth - 32
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 46
                Layout.preferredHeight: 46
                radius: width / 2
                color: popup.onWifi || popup.onLan ? Theme.primaryContainer : Theme.surfaceContainerHighest
                MaterialIcon {
                    anchors.centerIn: parent
                    text: popup.onLan && !popup.onWifi ? "lan"
                        : !popup.onWifi ? "wifi_off"
                        : popup.bars >= 3 ? "wifi" : popup.bars === 2 ? "wifi_2_bar" : "wifi_1_bar"
                    size: 26
                    fill: 1
                    color: popup.onWifi || popup.onLan ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    Layout.fillWidth: true
                    text: popup.onWifi ? WifiInfo.ssid : popup.onLan ? "Ethernet" : "Not connected"
                    elide: Text.ElideRight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurface
                }
                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: popup.onWifi ? (WifiInfo.security !== "" && WifiInfo.security !== "--"
                            ? "Connected · " + WifiInfo.security : "Connected")
                        : popup.onLan ? "Wired connection" : ""
                    elide: Text.ElideRight
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
            }
        }

        ColumnLayout {
            visible: popup.onWifi
            Layout.fillWidth: true
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Signal"
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: popup.quality + " · " + popup.signal + "%" + (WifiInfo.dbm !== 0 ? " · " + WifiInfo.dbm + " dBm" : "")
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.m3onSurface
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 8
                radius: 4
                color: Theme.surfaceContainerHighest
                Rectangle {
                    width: Math.max(parent.height, parent.width * Math.max(0, Math.min(100, popup.signal)) / 100)
                    height: parent.height
                    radius: 4
                    color: Theme.primary
                    Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                }
            }
        }

        RowLayout {
            visible: popup.onWifi
            Layout.fillWidth: true
            spacing: 8

            component Tile: Rectangle {
                id: tile
                property string label: ""
                property string value: ""
                property bool accent: false
                Layout.fillWidth: true
                Layout.preferredHeight: 52
                radius: Theme.r(16)
                color: accent ? Theme.primaryContainer : Theme.surfaceContainerHighest
                Column {
                    anchors.centerIn: parent
                    spacing: 1
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.value !== "" ? tile.value : "—"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: tile.accent ? Theme.m3onPrimaryContainer : Theme.m3onSurface
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.label
                        font.family: Theme.fontBody
                        font.pixelSize: 11
                        color: tile.accent ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                    }
                }
            }

            Tile { label: "Standard"; value: WifiInfo.standardName; accent: popup.wifi6 }
            Tile { label: "Band"; value: WifiInfo.band }
            Tile { label: "Speed"; value: WifiInfo.speed > 0 ? Math.round(WifiInfo.speed) + " Mbit/s" : "" }
        }

        RowLayout {
            visible: popup.onWifi
            Layout.fillWidth: true
            spacing: 6
            MaterialIcon {
                text: !WifiInfo.iwInstalled || WifiInfo.generation === 0 ? "help" : popup.wifi6 ? "check_circle" : "cancel"
                size: 18
                fill: 1
                color: popup.wifi6 ? Theme.primary : Theme.m3onSurfaceVariant
            }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                font.family: Theme.fontBody
                font.pixelSize: 12
                color: Theme.m3onSurfaceVariant
                text: !WifiInfo.iwInstalled ? "Install iw to see the Wi-Fi standard"
                    : WifiInfo.generation === 0 ? "Checking the Wi-Fi standard…"
                    : popup.wifi6 ? "wow you realy have wifi 6 huh"
                    : "Not Wi-Fi 6: connected with " + WifiInfo.standardName + (WifiInfo.standardCode !== "" ? " (" + WifiInfo.standardCode + ")" : "")
            }
        }
    }
}
