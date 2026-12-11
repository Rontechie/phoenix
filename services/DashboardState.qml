pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property bool open: false
    property double _changed: 0
    function show(): void { SidebarState.hide(); open = true; _changed = Date.now(); }
    function hide(): void { open = false; _changed = Date.now(); }
    function toggle(): void {
        if (Date.now() - _changed < 450) return;
        if (open) hide(); else show();
    }

    function cardOn(id: string): bool { return (Prefs.dashCards || []).indexOf(id) >= 0; }
    function setCard(id: string, on: bool): void {
        const cur = (Prefs.dashCards || []).filter(c => c !== id);
        const order = ["calendar", "clock", "user", "cpu", "memory", "disk", "battery", "media"];
        Prefs.dashCards = order.filter(c => c === id ? on : cur.indexOf(c) >= 0);
    }

    readonly property int histLen: 40
    property var cpuHist: []
    property var memHist: []
    property var diskHist: []
    function _push(arr, v) {
        const next = arr.length >= histLen ? arr.slice(1) : arr.slice();
        next.push(v);
        return next;
    }
    Connections {
        target: SystemStats
        function onCpuChanged() {
            root.cpuHist = root._push(root.cpuHist, SystemStats.cpu);
            root.memHist = root._push(root.memHist, SystemStats.mem);
            root.diskHist = root._push(root.diskHist, SystemStats.disk);
        }
    }

    IpcHandler {
        target: "dashboard"
        function toggle(): void { root.toggle(); }
        function open(): void { root.show(); }
        function close(): void { root.hide(); }
    }
}
