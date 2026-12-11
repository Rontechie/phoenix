pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    readonly property int defaultTemperature: 6000
    readonly property real gammaLowerLimit: 25

    property bool active: false
    property real gamma: 100
    property var manual: undefined          
    property bool installed: true           

    readonly property var profiles: [
        { id: "day", label: "Day", icon: "light_mode", on: false, temp: 6500, gamma: 100 },
        { id: "comfort", label: "Comfort", icon: "visibility", on: true, temp: 4500, gamma: 100 },
        { id: "reading", label: "Reading", icon: "menu_book", on: true, temp: 3500, gamma: 90 },
        { id: "night", label: "Night", icon: "bedtime", on: true, temp: 2500, gamma: 75 }
    ]
    readonly property string profile: {
        for (const q of profiles) {
            if (q.on !== active || Math.round(gamma) !== q.gamma) continue;
            if (!q.on || Prefs.nightTemp === q.temp) return q.id;
        }
        return "";
    }
    function applyProfile(id: string): void {
        for (const q of profiles) {
            if (q.id !== id) continue;
            if (q.on) Prefs.nightTemp = q.temp;
            toggle(q.on);
            setGamma(q.gamma);
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "command -v hyprsunset"]
        onExited: code => root.installed = code === 0
    }

    SystemClock {
        id: clk
        precision: SystemClock.Minutes
    }

    function toMin(s: string): int {
        const p = s.split(":");
        return (parseInt(p[0]) || 0) * 60 + (parseInt(p[1]) || 0);
    }
    readonly property int nowMin: clk.hours * 60 + clk.minutes
    readonly property bool shouldBeOn: {
        const a = toMin(Prefs.nightFrom);
        const b = toMin(Prefs.nightTo);
        const t = nowMin;
        return a < b ? (t >= a && t <= b) : (t >= a || t <= b);
    }

    onShouldBeOnChanged: { manual = undefined; ensure(); }
    Connections {
        target: Prefs
        function onNightAutoChanged() { root.manual = undefined; root.ensure(); }
        function onNightTempChanged() { if (root.active) root.enable(); }
    }

    function ensure(): void {
        if (!Prefs.nightAuto || manual !== undefined) return;
        if (shouldBeOn) enable(); else disable();
    }
    function start(): void { Quickshell.execDetached(["sh", "-c", "pidof hyprsunset >/dev/null || hyprsunset"]); }
    function enable(): void {
        active = true;
        start();
        Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(Prefs.nightTemp)]);
    }
    function disable(): void {
        active = false;
        Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(defaultTemperature)]);
    }
    function toggle(on): void {
        manual = on !== undefined ? on : !active;
        if (manual) enable(); else disable();
    }
    function setGamma(g: real): void {
        gamma = Math.max(gammaLowerLimit, Math.min(100, g));
        Prefs.displayGamma = gamma;
        start();
        Quickshell.execDetached(["hyprctl", "hyprsunset", "gamma", String(Math.round(gamma))]);
    }

    function fetchState(): void { if (!stateP.running) stateP.running = true; }
    Process {
        id: stateP
        command: ["hyprctl", "hyprsunset", "temperature"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const o = text.trim();
                root.active = o.length > 0 && !o.startsWith("Couldn't") && parseInt(o) !== root.defaultTemperature && !isNaN(parseInt(o));
            }
        }
    }
    Timer {
        interval: 2500
        running: true
        onTriggered: if (Prefs.displayGamma < 100 && root.installed) root.setGamma(Prefs.displayGamma)
    }

    function init(): void { fetchState(); }
    Component.onCompleted: ensure()

    IpcHandler {
        target: "display"
        function night(action: string): void { root.toggle(action === "on" ? true : action === "off" ? false : undefined); }
        function temperature(kelvin: int): void { Prefs.nightTemp = Math.max(1200, Math.min(6500, kelvin)); }
        function gamma(percent: int): void { root.setGamma(percent); }
        function profile(id: string): void { root.applyProfile(id); }
    }
}
