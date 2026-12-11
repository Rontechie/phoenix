pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property bool idleInhibited: idleP.running
    function toggleIdle(): void { idleP.running = !idleP.running; }
    Process {
        id: idleP
        command: ["systemd-inhibit", "--what=idle", "--who=phoenix", "--why=Keep awake from the sidebar", "--mode=block", "sleep", "infinity"]
    }

    property bool gameMode: false
    function toggleGameMode(): void {
        if (!gameMode) {
            Quickshell.execDetached(["hyprctl", "--batch",
                "keyword animations:enabled 0; keyword decoration:shadow:enabled 0; keyword decoration:blur:enabled 0; "
                + "keyword general:gaps_in 0; keyword general:gaps_out 0; keyword general:border_size 1; "
                + "keyword decoration:rounding 0; keyword general:allow_tearing 1"]);
            gameMode = true;
        } else {
            Quickshell.execDetached(["hyprctl", "reload"]);
            gameMode = false;
        }
    }
    Process {
        running: true
        command: ["hyprctl", "getoption", "animations:enabled", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.gameMode = JSON.parse(text).int === 0; } catch (e) {}
            }
        }
    }

    function pickColor(): void {
        SidebarState.hide();
        pickTimer.restart();
    }
    Timer {
        id: pickTimer
        interval: 300
        onTriggered: Quickshell.execDetached(["hyprpicker", "-a"])
    }
}
