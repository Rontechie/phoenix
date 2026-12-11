pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string hostname: ""
    property string device: ""
    property string distro: ""
    property string kernel: ""
    property string cpu: ""
    property string memory: ""
    property string uptime: ""
    property string qsVersion: ""
    property string compositor: ""
    readonly property string shellVersion: "phoenix 1.0"
    readonly property string shellPath: Quickshell.shellPath("")

    function load(): void { if (!p.running) p.running = true; }

    Process {
        id: p
        command: ["sh", "-c",
            "echo hostname=$(hostname 2>/dev/null); "
            + "echo device=$(cat /sys/devices/virtual/dmi/id/product_version 2>/dev/null || cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null); "
            + ". /etc/os-release 2>/dev/null; echo distro=$PRETTY_NAME; "
            + "echo kernel=$(uname -r); "
            + "echo cpu=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//'); "
            + "echo memory=$(awk '/MemTotal/{printf \"%.1f GiB\", $2/1048576}' /proc/meminfo); "
            + "echo uptime=$(uptime -p 2>/dev/null | sed 's/^up //'); "
            + "echo qs=$(qs --version 2>/dev/null | head -n1); "
            + "echo wm=${XDG_CURRENT_DESKTOP:-unknown}"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.split("\n")) {
                    const i = line.indexOf("=");
                    if (i < 0) continue;
                    const k = line.slice(0, i);
                    const v = line.slice(i + 1).trim();
                    if (k === "hostname") root.hostname = v;
                    else if (k === "device") root.device = v;
                    else if (k === "distro") root.distro = v;
                    else if (k === "kernel") root.kernel = v;
                    else if (k === "cpu") root.cpu = v;
                    else if (k === "memory") root.memory = v;
                    else if (k === "uptime") root.uptime = v;
                    else if (k === "qs") root.qsVersion = v;
                    else if (k === "wm") root.compositor = v;
                }
            }
        }
    }
}
