pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property real cpu: 0
    property real mem: 0
    property real disk: 0

    property real _prevTotal: 0
    property real _prevIdle: 0

    Process {
        id: proc
        command: [
            "sh", "-c",
            "head -n1 /proc/stat; "
            + "awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf \"%d\\n\", (t-a)*100/t}' /proc/meminfo; "
            + "df --output=pcent / | tail -n1 | tr -dc '0-9'"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                if (lines.length < 3)
                    return;

                const f = lines[0].trim().split(/\s+/).slice(1, 9).map(Number);
                const idle = f[3] + f[4];
                const total = f.reduce((a, b) => a + b, 0);
                const dTotal = total - root._prevTotal;
                const dIdle = idle - root._prevIdle;
                if (root._prevTotal > 0 && dTotal > 0)
                    root.cpu = Math.max(0, Math.min(100, 100 * (1 - dIdle / dTotal)));
                root._prevTotal = total;
                root._prevIdle = idle;

                root.mem = Number(lines[1]);
                root.disk = Number(lines[2]);
            }
        }
    }

    Timer {
        interval: Math.max(1, Prefs.statsIntervalSec) * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }
}
