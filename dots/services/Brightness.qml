pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool available: false
    property real value: 1          
    property real _pending: -1

    function refresh(): void { if (!readP.running) readP.running = true; }

    function set(v: real): void {
        root.value = Math.max(0, Math.min(1, v));
        root._pending = root.value;
        throttle.restart();
    }

    Process {
        id: readP
        command: ["brightnessctl", "-c", "backlight", "-m"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\n")[0].split(",");
                const max = parseInt(f[4]);
                if (f.length >= 5 && max > 0) {
                    root.available = true;
                    if (root._pending < 0) root.value = parseInt(f[2]) / max;
                } else {
                    root.available = false;
                }
            }
        }
    }

    Process { id: setP }

    Timer {
        id: throttle
        interval: 50
        onTriggered: {
            if (root._pending < 0 || setP.running) {
                if (root._pending >= 0) throttle.restart();
                return;
            }
            setP.command = ["brightnessctl", "-c", "backlight", "set", Math.round(root._pending * 100) + "%"];
            setP.running = true;
            root._pending = -1;
        }
    }
}
