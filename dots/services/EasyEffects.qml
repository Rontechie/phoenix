pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int watching: 0                 
    property bool checked: false             
    property bool installed: false
    property bool running: false
    property bool hasSocat: false
    property bool hasSocket: false
    property bool bypassed: false
    property var presets: []
    property string active: ""
    property int numBands: 0                 
    property var gains: []                   
    property var freqs: []                   
    readonly property real maxDb: 12
    readonly property real fMin: 20
    readonly property real fMax: 20000

    readonly property string problem: !checked ? "Checking EasyEffects..."
        : !installed ? "EasyEffects is not installed"
        : !running ? "EasyEffects is not running"
        : !hasSocat ? "Install socat to control EasyEffects"
        : !hasSocket ? "EasyEffects has no local server (needs version 8)"
        : ""

    onWatchingChanged: if (watching > 0) refresh()

    function freqLabel(f: real): string {
        if (!(f > 0)) return "";
        return f >= 1000 ? (Math.round(f / 100) / 10) + "k" : String(Math.round(f));
    }
    function freqText(f: real): string {
        if (!(f > 0)) return "-";
        return f >= 1000 ? Number((f / 1000).toPrecision(3)) + " kHz" : Math.round(f) + " Hz";
    }
    function gainText(g: real): string {
        const v = Math.round(g * 10) / 10;
        return (v > 0 ? "+" : "") + v.toFixed(1) + " dB";
    }
    function spreadFreq(i: int, n: int): real {
        if (n <= 1) return 1000;
        return Number((31.5 * Math.pow(16000 / 31.5, i / (n - 1))).toPrecision(3));
    }

    readonly property string sh: [
        "S=\"$XDG_RUNTIME_DIR/EasyEffectsServer\"",
        "q() { r=$(printf '%s\\n' \"$1\" | socat -t 0.4 - \"UNIX-CONNECT:$S\" 2>/dev/null | head -n1); printf '%s\\n' \"$r\"; }"
    ].join("\n")

    function refresh(): void {
        if (!reader.running) reader.running = true;
    }

    Process {
        id: reader
        command: ["sh", "-c", root.sh + "\n" + [
            "echo '@installed'; command -v easyeffects >/dev/null 2>&1 && echo 1 || echo 0",
            "echo '@running'; pgrep -x easyeffects >/dev/null 2>&1 && echo 1 || echo 0",
            "echo '@socat'; command -v socat >/dev/null 2>&1 && echo 1 || echo 0",
            "echo '@socket'; [ -S \"$S\" ] && echo 1 || echo 0",
            "echo '@presets'",
            "for d in \"$HOME/.config/easyeffects/output\" \"$HOME/.var/app/com.github.wwmm.easyeffects/config/easyeffects/output\" /usr/share/easyeffects/output; do",
            "  [ -d \"$d\" ] && for f in \"$d\"/*.json; do [ -e \"$f\" ] && basename \"$f\" .json; done",
            "done",
            "echo '@active'; q get_last_loaded_preset:output",
            "echo '@bypass'; q get_global_bypass",
            "n=$(q get_property:output:equalizer:0:numBands | grep -o '[0-9][0-9]*' | head -n1); n=${n:-0}",
            "echo '@numbands'; echo $n",
            "echo '@bands'",
            "i=0; while [ \"$i\" -lt \"$n\" ]; do",
            "  ( g=$(q \"get_property:output:equalizer:0:left:band${i}Gain\"); f=$(q \"get_property:output:equalizer:0:left:band${i}Frequency\"); echo \"$i|$g|$f\" ) &",
            "  i=$((i+1))",
            "  [ $((i % 16)) -eq 0 ] && wait",
            "done; wait"
        ].join("\n")]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    function num(s: string): real {
        const m = /-?\d+(\.\d+)?/.exec(s || "");
        return m ? Number(m[0]) : NaN;
    }

    function parse(out: string): void {
        const sec = ({});
        let cur = "";
        const lines = out.split("\n");
        for (let i = 0; i < lines.length; i++) {
            const l = lines[i];
            if (l.charAt(0) === "@") { cur = l.substring(1).trim(); sec[cur] = []; }
            else if (cur !== "" && l.trim() !== "") sec[cur].push(l.trim());
        }
        const one = k => (sec[k] && sec[k].length > 0 ? sec[k][0] : "");

        checked = true;
        installed = one("installed") === "1";
        running = one("running") === "1";
        hasSocat = one("socat") === "1";
        hasSocket = one("socket") === "1";
        bypassed = one("bypass") === "1";
        active = one("active");

        const seen = ({});
        presets = (sec["presets"] || []).filter(p => seen[p] ? false : (seen[p] = true));

        const n = Math.max(0, Math.min(64, Math.round(num(one("numbands")) || 0)));
        const g = new Array(n).fill(0);
        const f = new Array(n).fill(0);
        for (const l of (sec["bands"] || [])) {
            const p = l.split("|");
            const idx = Number(p[0]);
            if (!(idx >= 0 && idx < n)) continue;
            const gv = num(p[1]);
            const fv = num(p[2]);
            g[idx] = isNaN(gv) ? 0 : gv;
            f[idx] = isNaN(fv) ? 0 : fv;
        }
        for (let i = 0; i < n; i++) if (!(f[i] > 0)) f[i] = spreadFreq(i, n);
        numBands = n;
        console.log("EasyEffects raw: numbands=" + JSON.stringify(sec["numbands"]) + " active=" + JSON.stringify(sec["active"])
            + " bypass=" + JSON.stringify(sec["bypass"]) + " band0=" + JSON.stringify((sec["bands"] || [])[0]))
        console.log("EasyEffects: installed=" + installed + " running=" + running + " socat=" + hasSocat
            + " socket=" + hasSocket + " bands=" + n + " presets=" + presets.length);
        if (!dragging || gains.length !== n) { gains = g; freqs = f; }
    }

    property bool dragging: false
    property var pending: ({})       

    Timer { id: flush; interval: 70; onTriggered: root.writeBands() }

    function touch(i: int): var {
        if (!pending[i]) pending[i] = ({});
        return pending[i];
    }
    function setGain(i: int, db: real): void {
        if (i < 0 || i >= numBands) return;
        const v = Math.max(-maxDb, Math.min(maxDb, db));
        const g = gains.slice();
        g[i] = v;
        gains = g;
        touch(i).g = v;
        flush.restart();
    }
    function setFreq(i: int, hz: real): void {
        if (i < 0 || i >= numBands) return;
        const v = Number(Math.max(fMin, Math.min(fMax, hz)).toPrecision(3));
        const f = freqs.slice();
        f[i] = v;
        freqs = f;
        touch(i).f = v;
        flush.restart();
    }
    function nudgeFreq(i: int, steps: int): void {
        if (i < 0 || i >= numBands) return;
        setFreq(i, freqs[i] * Math.pow(2, steps / 6));
    }

    function flat(): void {
        for (let i = 0; i < numBands; i++) setGain(i, 0);
    }

    readonly property var bandSteps: [4, 6, 8, 10, 12, 16, 20, 24, 32]
    function stepBands(dir: int): void {
        if (numBands < 1) return;
        let target = numBands;
        if (dir < 0) {
            for (let i = bandSteps.length - 1; i >= 0; i--) if (bandSteps[i] < numBands) { target = bandSteps[i]; break; }
            if (target === numBands) target = bandSteps[0];
        } else {
            for (let i = 0; i < bandSteps.length; i++) if (bandSteps[i] > numBands) { target = bandSteps[i]; break; }
        }
        setBandCount(target);
    }
    function setBandCount(n: int): void {
        const want = Math.max(2, Math.min(32, Math.round(n)));
        if (!running || numBands < 1 || want === numBands) return;
        const pts = [];
        for (let i = 0; i < numBands; i++) pts.push({ f: freqs[i] > 0 ? freqs[i] : spreadFreq(i, numBands), g: gains[i] || 0 });
        pts.sort((a, b) => a.f - b.f);
        const at = hz => {
            if (hz <= pts[0].f) return pts[0].g;
            if (hz >= pts[pts.length - 1].f) return pts[pts.length - 1].g;
            for (let i = 0; i < pts.length - 1; i++) {
                if (hz <= pts[i + 1].f) {
                    const t = Math.log(hz / pts[i].f) / Math.log(pts[i + 1].f / pts[i].f);
                    return pts[i].g + t * (pts[i + 1].g - pts[i].g);
                }
            }
            return 0;
        };
        const g = [];
        const f = [];
        for (let i = 0; i < want; i++) {
            const hz = spreadFreq(i, want);
            f.push(hz);
            g.push(Math.max(-maxDb, Math.min(maxDb, Math.round(at(hz) * 2) / 2)));
        }
        const cmds = ["q set_property:output:equalizer:0:numBands:" + want + " >/dev/null"];
        for (let i = 0; i < want; i++) {
            for (const c of ["left", "right"]) {
                cmds.push("q set_property:output:equalizer:0:" + c + ":band" + i + "Gain:" + g[i].toFixed(1) + " >/dev/null &");
                cmds.push("q set_property:output:equalizer:0:" + c + ":band" + i + "Frequency:" + f[i] + " >/dev/null &");
            }
            if ((i + 1) % 8 === 0) cmds.push("wait");
        }
        cmds.push("wait");
        pending = ({});
        numBands = want;
        gains = g;
        freqs = f;
        resizer.command = ["sh", "-c", sh + "\n" + cmds.join("\n")];
        resizer.running = true;
    }
    Process {
        id: resizer
        onExited: refreshLater.restart()
    }
    function spread(): void {
        for (let i = 0; i < numBands; i++) setFreq(i, spreadFreq(i, numBands));
    }

    function writeBands(): void {
        if (writer.running) { flush.restart(); return; }
        const keys = Object.keys(pending);
        if (keys.length === 0) return;
        const cmds = [];
        for (const k of keys) {
            const e = pending[k];
            for (const c of ["left", "right"]) {
                if (e.g !== undefined)
                    cmds.push("q set_property:output:equalizer:0:" + c + ":band" + k + "Gain:" + Number(e.g).toFixed(1) + " >/dev/null &");
                if (e.f !== undefined)
                    cmds.push("q set_property:output:equalizer:0:" + c + ":band" + k + "Frequency:" + e.f + " >/dev/null &");
            }
        }
        cmds.push("wait");
        pending = ({});
        writer.command = ["sh", "-c", sh + "\n" + cmds.join("\n")];
        writer.running = true;
    }
    Process { id: writer }

    function loadPreset(name: string): void {
        if (!running) return;
        active = name;
        loader.command = ["sh", "-c", sh + "\nq 'load_preset:output:" + name.replace(/'/g, "'\\''") + "'"];
        loader.running = true;
    }
    Process {
        id: loader
        onExited: refreshLater.restart()
    }

    function setBypass(on: bool): void {
        if (!running) return;
        bypassed = on;
        bypasser.command = ["sh", "-c", sh + "\nq global_bypass:" + (on ? "1" : "0")];
        bypasser.running = true;
    }
    Process { id: bypasser }

    function start(): void {
        Quickshell.execDetached(["easyeffects", "--gapplication-service"]);
        refreshLater.interval = 1800;
        refreshLater.restart();
    }

    Timer {
        id: refreshLater
        interval: 450
        onTriggered: { interval = 450; root.refresh(); }
    }
}
