pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property int watching: 0
    readonly property int bars: 16
    property bool available: false
    property var values: new Array(16).fill(0)   
    readonly property bool live: available && watching > 0 && Media.playing && Prefs.mediaVisualizer

    onLiveChanged: {
        if (!live) values = new Array(16).fill(0);
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v cava"]
        onExited: code => root.available = code === 0
    }

    Process {
        id: cava
        running: root.live
        command: ["sh", "-c", [
            "f=\"${XDG_RUNTIME_DIR:-/tmp}/phoenix-cava.conf\"",
            "cat > \"$f\" <<'EOF'",
            "[general]",
            "bars = 16",
            "framerate = 30",
            "[output]",
            "method = raw",
            "raw_target = /dev/stdout",
            "data_format = ascii",
            "ascii_max_range = 100",
            "bar_delimiter = 59",
            "frame_delimiter = 10",
            "[smoothing]",
            "noise_reduction = 55",
            "EOF",
            "exec cava -p \"$f\""
        ].join("\n")]
        stdout: SplitParser {
            onRead: line => {
                const a = line.split(";").filter(x => x !== "").map(x => Math.min(1, (Number(x) || 0) / 100));
                if (a.length > 0) root.values = a;
            }
        }
    }
}
