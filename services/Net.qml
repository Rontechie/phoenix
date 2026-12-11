pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property int watching: 0

    property bool wifiEnabled: false
    property var networks: []        
    property var saved: []           
    property var devices: []         
    property var detail: ({})        
    property string detailDevice: ""
    property string error: ""
    property bool busy: false
    property bool scanning: scanP.running

    readonly property var wifiDevice: devices.find(d => d.type === "wifi") ?? null
    readonly property var activeWifi: networks.find(n => n.active) ?? null
    readonly property var ethernet: devices.filter(d => d.type === "ethernet")
    readonly property var savedWifi: saved.filter(c => c.type === "802-11-wireless")
    readonly property var vpns: saved.filter(c => c.type === "vpn" || c.type === "wireguard")

    function isSaved(ssid: string): bool { return savedWifi.some(c => c.name === ssid); }
    function isSecured(n): bool { return n.security !== "" && n.security !== "--"; }

    function splitTerse(line: string): var {
        const out = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const ch = line[i];
            if (ch === "\\" && i + 1 < line.length) {
                cur += line[i + 1];
                i++;
            } else if (ch === ":") {
                out.push(cur);
                cur = "";
            } else {
                cur += ch;
            }
        }
        out.push(cur);
        return out;
    }
    function rows(text: string): var {
        return text.split("\n").filter(l => l.length > 0).map(l => splitTerse(l));
    }

    function run(cmd: var): void {
        if (actionP.running) return;
        root.error = "";
        root.busy = true;
        actionP.command = cmd;
        actionP.running = true;
    }
    function setWifi(on: bool): void { run(["nmcli", "radio", "wifi", on ? "on" : "off"]); }
    function connect(ssid: string, password: string): void {
        const cmd = ["nmcli", "-w", "30", "dev", "wifi", "connect", ssid];
        if (password !== "") cmd.push("password", password);
        run(cmd);
    }
    function connectHidden(ssid: string, password: string): void {
        const cmd = ["nmcli", "-w", "30", "dev", "wifi", "connect", ssid, "hidden", "yes"];
        if (password !== "") cmd.push("password", password);
        run(cmd);
    }
    function disconnectWifi(): void {
        if (wifiDevice) run(["nmcli", "device", "disconnect", wifiDevice.device]);
    }
    function forget(name: string): void { run(["nmcli", "connection", "delete", name]); }
    function vpnUp(name: string): void { run(["nmcli", "connection", "up", name]); }
    function vpnDown(name: string): void { run(["nmcli", "connection", "down", name]); }
    function ethUp(dev: string): void { run(["nmcli", "device", "connect", dev]); }
    function ethDown(dev: string): void { run(["nmcli", "device", "disconnect", dev]); }
    function importVpn(type: string, file: string): void {
        run(["nmcli", "connection", "import", "type", type, "file", file]);
    }
    function rescan(): void { if (!scanP.running) scanP.running = true; }

    function refresh(): void {
        radioP.running = true;
        devP.running = true;
        savedP.running = true;
        wifiP.running = true;
    }

    function loadDetails(dev: string): void {
        detailDevice = dev;
        detail = ({});
        detailP.command = ["nmcli", "-t", "dev", "show", dev];
        detailP.running = true;
    }

    Process {
        id: radioP
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiEnabled = text.trim() === "enabled"
        }
    }

    Process {
        id: wifiP
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const best = {};
                for (const f of root.rows(text)) {
                    const ssid = f[1];
                    if (!ssid) continue;
                    const n = { ssid: ssid, signal: parseInt(f[2]) || 0, security: f[3] || "", active: f[0] === "*" };
                    const prev = best[ssid];
                    if (!prev || n.active || (!prev.active && n.signal > prev.signal)) best[ssid] = n;
                }
                root.networks = Object.values(best).sort((a, b) => (b.active - a.active) || (b.signal - a.signal));
            }
        }
    }

    Process {
        id: savedP
        command: ["nmcli", "-t", "-f", "NAME,UUID,TYPE,DEVICE", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: root.saved = root.rows(text).map(f => ({ name: f[0], uuid: f[1], type: f[2], device: f[3] || "" }))
        }
    }

    Process {
        id: devP
        command: ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device", "status"]
        stdout: StdioCollector {
            onStreamFinished: root.devices = root.rows(text).map(f => ({ device: f[0], type: f[1], state: f[2], connection: f[3] || "" }))
        }
    }

    Process {
        id: detailP
        stdout: StdioCollector {
            onStreamFinished: {
                const d = { dns: [] };
                for (const f of root.rows(text)) {
                    const k = f[0];
                    const v = f[1] ?? "";
                    if (k.startsWith("IP4.ADDRESS") && !d.ip) d.ip = v;
                    else if (k.startsWith("IP6.ADDRESS") && !d.ip6) d.ip6 = v;
                    else if (k === "IP4.GATEWAY") d.gateway = v;
                    else if (k.startsWith("IP4.DNS")) d.dns.push(v);
                    else if (k === "GENERAL.HWADDR") d.mac = v;
                    else if (k === "GENERAL.STATE") d.state = v;
                    else if (k === "GENERAL.CONNECTION") d.connection = v;
                    else if (k === "GENERAL.MTU") d.mtu = v;
                }
                root.detail = d;
            }
        }
    }

    Process {
        id: scanP
        command: ["nmcli", "dev", "wifi", "rescan"]
        onExited: afterScan.restart()
    }
    Timer {
        id: afterScan
        interval: 1800
        onTriggered: wifiP.running = true
    }

    Process {
        id: actionP
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") root.error = text.trim()
        }
        onExited: {
            root.busy = false;
            root.refresh();
            if (root.detailDevice !== "") root.loadDetails(root.detailDevice);
        }
    }

    Timer {
        running: root.watching > 0
        repeat: true
        interval: 4000
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    Timer {
        running: root.watching > 0 && root.wifiEnabled
        repeat: true
        interval: Math.max(5, Prefs.wifiRescanSec) * 1000
        onTriggered: root.rescan()
    }
}
