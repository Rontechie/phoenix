pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int watching: 0
    property bool iwInstalled: false

    property string linkIface: ""
    property string linkSsid: ""
    readonly property string iface: linkIface !== "" ? linkIface : (Net.wifiDevice ? Net.wifiDevice.device : "")

    property int freq: 0              
    property int dbm: 0               
    property real speed: 0            
    property int generation: 0        

    readonly property bool connected: Net.activeWifi !== null || linkSsid !== ""
    readonly property string ssid: Net.activeWifi ? Net.activeWifi.ssid : linkSsid
    readonly property string security: Net.activeWifi ? Net.activeWifi.security : ""
    readonly property int signalPct: Net.activeWifi ? Net.activeWifi.signal
        : (dbm !== 0 ? Math.max(0, Math.min(100, 2 * (dbm + 100))) : 0)

    readonly property bool is6e: generation === 6 && freq >= 5925
    readonly property string standardName: generation === 0 ? "" : (is6e ? "Wi-Fi 6E" : "Wi-Fi " + generation)
    readonly property string standardCode: generation === 7 ? "802.11be" : generation === 6 ? "802.11ax"
        : generation === 5 ? "802.11ac" : generation === 4 ? "802.11n" : ""
    readonly property string band: freq >= 5925 ? "6 GHz" : freq >= 4900 ? "5 GHz" : freq > 0 ? "2.4 GHz" : ""

    function reset() {
        freq = 0;
        dbm = 0;
        speed = 0;
        generation = 0;
    }

    function parseDev(t) {
        let cur = null;
        const list = [];
        for (const line of t.split("\n")) {
            const mi = line.match(/^\s*Interface\s+(\S+)/);
            if (mi) {
                cur = { name: mi[1], ssid: "", type: "" };
                list.push(cur);
                continue;
            }
            if (!cur) continue;
            const ms = line.match(/^\s*ssid\s+(.+)$/);
            if (ms) cur.ssid = ms[1].trim();
            const mt = line.match(/^\s*type\s+(\S+)/);
            if (mt) cur.type = mt[1];
        }
        const managed = list.filter(i => i.type === "managed");
        const pick = managed.find(i => i.ssid !== "") ?? managed[0] ?? null;
        linkIface = pick ? pick.name : "";
        linkSsid = pick ? pick.ssid : "";
        if (linkSsid !== "") {
            linkP.running = true;
        } else {
            reset();
        }
    }

    function parseLink(t) {
        const f = t.match(/freq:\s*(\d+)/);
        const s = t.match(/signal:\s*(-?\d+)/);
        const tx = t.match(/tx bitrate:\s*([\d.]+) MBit\/s([^\n]*)/) || t.match(/rx bitrate:\s*([\d.]+) MBit\/s([^\n]*)/);
        freq = f ? parseInt(f[1]) : 0;
        dbm = s ? parseInt(s[1]) : 0;
        speed = tx ? parseFloat(tx[1]) : 0;
        const flags = tx ? tx[2] : "";
        generation = /EHT-MCS/.test(flags) ? 7 : /HE-MCS/.test(flags) ? 6 : /VHT-MCS/.test(flags) ? 5
            : /MCS/.test(flags) ? 4 : (tx ? 3 : 0);
    }

    function refresh() { if (iwInstalled && !devP.running && !linkP.running) devP.running = true; }

    Process {
        running: true
        command: ["sh", "-c", "command -v iw"]
        onExited: code => root.iwInstalled = code === 0
    }
    Process {
        id: devP
        command: ["iw", "dev"]
        stdout: StdioCollector {
            onStreamFinished: root.parseDev(text)
        }
    }
    Process {
        id: linkP
        command: ["iw", "dev", root.linkIface, "link"]
        stdout: StdioCollector {
            onStreamFinished: root.parseLink(text)
        }
    }
    Timer {
        interval: 3000
        repeat: true
        running: root.watching > 0 && root.iwInstalled
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    onIwInstalledChanged: if (iwInstalled && watching > 0) refresh()
}
