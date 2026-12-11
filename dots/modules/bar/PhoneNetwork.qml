import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.config
import qs.services
import qs.theme

RowLayout {
    id: root
    spacing: 9 * k

    readonly property real k: Prefs.barFontScale

    readonly property bool viaEthernet: Net.ethernet.some(d => d.state === "connected")
    readonly property bool viaWifi: WifiInfo.connected


    readonly property bool hasModem: Net.devices.some(d => d.type === "gsm" || d.type === "cdma")
    property int modemQuality: 0          
    property string modemTech: ""         
    readonly property int bars: modemQuality >= 75 ? 4 : modemQuality >= 50 ? 3 : modemQuality >= 25 ? 2 : modemQuality > 0 ? 1 : 0

    readonly property string label: Prefs.phoneLabel !== "" ? Prefs.phoneLabel
        : hasModem && modemTech !== "" ? modemTech
        : viaEthernet ? "LAN" : viaWifi ? "" : "No net"

    readonly property int wifiBars: {
        if (!viaWifi) return 0;
        const sg = WifiInfo.signalPct;
        return sg >= 75 ? 4 : sg >= 50 ? 3 : sg >= 25 ? 2 : 1;
    }

    Process {
        id: modemP
        command: ["mmcli", "-m", "any", "-J"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const g = JSON.parse(text).modem.generic;
                    root.modemQuality = parseInt(g["signal-quality"].value) || 0;
                    const t = (g["access-technologies"] || []).join(",").toLowerCase();
                    root.modemTech = t.indexOf("5gnr") >= 0 ? "5G" : t.indexOf("lte") >= 0 ? "LTE"
                        : /umts|hspa|hsdpa|hsupa/.test(t) ? "3G" : /edge|gprs|gsm/.test(t) ? "2G" : "";
                } catch (e) {
                    root.modemQuality = 0;
                    root.modemTech = "";
                }
            }
        }
    }
    Timer {
        interval: 10000
        running: root.hasModem
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!modemP.running) modemP.running = true
    }

    Component.onCompleted: { Net.watching++; Net.refresh(); WifiInfo.watching++; }
    Component.onDestruction: { Net.watching--; WifiInfo.watching--; }

    Text {
        visible: root.label !== ""
        text: root.label
        font.family: Theme.fontBody
        font.pixelSize: 15 * root.k
        font.weight: Font.Black
        font.letterSpacing: -0.3
        color: Theme.m3onSurface
    }

    Row {
        visible: root.hasModem
        spacing: 2.5 * root.k
        Layout.alignment: Qt.AlignVCenter
        Repeater {
            model: 4
            Rectangle {
                required property int index
                width: 3.6 * root.k
                height: (5 + index * 3.4) * root.k
                radius: width / 2
                anchors.bottom: parent.bottom
                color: index < root.bars ? Theme.m3onSurface : Qt.alpha(Theme.m3onSurface, 0.3)
                Behavior on color { ColorAnimation { duration: 200 } }
            }
        }
    }

    MaterialIcon {
        Layout.alignment: Qt.AlignVCenter
        text: root.viaEthernet ? "lan"
            : !root.viaWifi ? "wifi_off"
            : root.wifiBars >= 3 ? "wifi" : root.wifiBars === 2 ? "wifi_2_bar" : "wifi_1_bar"
        size: 20 * root.k
        fill: 1
        color: root.viaEthernet || root.viaWifi ? Theme.m3onSurface : Qt.alpha(Theme.m3onSurface, 0.45)
    }
}
