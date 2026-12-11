pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int watching: 0

    property real memTotal: 0         
    property real memUsed: 0
    property real swapTotal: 0
    property real swapUsed: 0
    readonly property real memFree: Math.max(0, memTotal - memUsed)
    readonly property real swapFree: Math.max(0, swapTotal - swapUsed)

    function refresh() { if (!proc.running) proc.running = true; }

    Process {
        id: proc
        command: ["awk", "/MemTotal/{t=$2} /MemAvailable/{a=$2} /SwapTotal/{st=$2} /SwapFree/{sf=$2} END{printf \"%d %d %d %d\\n\", t,a,st,sf}", "/proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                const n = text.trim().split(/\s+/).map(Number);
                if (n.length < 4) return;
                root.memTotal = n[0] * 1024;
                root.memUsed = (n[0] - n[1]) * 1024;
                root.swapTotal = n[2] * 1024;
                root.swapUsed = (n[2] - n[3]) * 1024;
            }
        }
    }
    Timer {
        interval: 2000
        repeat: true
        running: root.watching > 0
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
