pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import qs.config
import qs.services

Singleton {
    id: root

    property string kind: "volume"
    property bool shown: false
    property bool hold: false

    readonly property var audio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property var micAudio: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.audio : null
    readonly property bool muted: audio ? audio.muted : false
    readonly property bool micMuted: micAudio ? micAudio.muted : false

    property bool capsOn: false
    property bool numOn: false
    property string layoutName: ""

    readonly property bool isToggle: kind === "capslock" || kind === "numlock" || kind === "layout"
    readonly property bool isMuted: kind === "volume" ? muted : kind === "mic" ? micMuted : false
    readonly property real value: {
        if (kind === "brightness") return Brightness.value;
        if (kind === "mic") return micMuted ? 0 : (micAudio ? micAudio.volume : 0);
        if (kind === "volume") return muted ? 0 : (audio ? audio.volume : 0);
        return 0;
    }
    readonly property bool on: kind === "capslock" ? capsOn : kind === "numlock" ? numOn : true
    readonly property string title: {
        switch (kind) {
        case "capslock": return "Caps lock";
        case "numlock": return "Num lock";
        case "layout": return "Keyboard layout";
        case "mic": return "Microphone";
        case "brightness": return "Brightness";
        }
        return "Volume";
    }
    readonly property string status: kind === "layout" ? layoutName : (on ? "On" : "Off")
    readonly property string icon: {
        switch (kind) {
        case "brightness": return value < 0.34 ? "brightness_low" : value < 0.67 ? "brightness_medium" : "brightness_high";
        case "mic": return micMuted || value <= 0 ? "mic_off" : "mic";
        case "capslock": return "keyboard_capslock";
        case "numlock": return "dialpad";
        case "layout": return "keyboard";
        }
        return Audio.volumeIcon(audio ? audio.volume : 0, muted);
    }

    function allowed(k: string): bool {
        if (!Prefs.osdEnabled) return false;
        switch (k) {
        case "volume": return Prefs.osdVolume;
        case "mic": return Prefs.osdMic;
        case "brightness": return Prefs.osdBrightness && Brightness.available;
        case "capslock":
        case "numlock": return Prefs.osdLocks;
        case "layout": return Prefs.osdLayout;
        }
        return false;
    }

    function show(k: string): void {
        if (!allowed(k)) return;
        kind = k;
        shown = true;
        if (hold) hide.stop();
        else hide.restart();
    }

    function toggleMute(): void {
        if (kind === "volume" && audio) audio.muted = !audio.muted;
        else if (kind === "mic" && micAudio) micAudio.muted = !micAudio.muted;
    }
    function setValue(v: real): void {
        const x = Math.max(0, Math.min(1, v));
        if (kind === "volume" && audio) {
            audio.volume = x;
            if (x > 0 && audio.muted) audio.muted = false;
        } else if (kind === "mic" && micAudio) {
            micAudio.volume = x;
            if (x > 0 && micAudio.muted) micAudio.muted = false;
        } else if (kind === "brightness") {
            Brightness.set(x);
        }
        if (!hold) hide.restart();
    }

    property bool quiet: true
    Timer {
        interval: 2000
        running: true
        onTriggered: root.quiet = false
    }
    Timer {
        id: settle
        interval: 500
        onTriggered: root.quiet = false
    }
    onAudioChanged: { quiet = true; settle.restart(); }
    onMicAudioChanged: { quiet = true; settle.restart(); }

    Timer {
        id: hide
        interval: Math.max(600, Prefs.osdTimeout)
        onTriggered: root.shown = false
    }
    onHoldChanged: {
        if (hold) hide.stop();
        else if (shown) hide.restart();
    }

    PwObjectTracker {
        objects: {
            const l = [];
            if (Pipewire.defaultAudioSink) l.push(Pipewire.defaultAudioSink);
            if (Pipewire.defaultAudioSource) l.push(Pipewire.defaultAudioSource);
            return l;
        }
    }

    Connections {
        target: root.audio
        ignoreUnknownSignals: true
        function onVolumeChanged() { if (!root.quiet) root.show("volume"); }
        function onMutedChanged() { if (!root.quiet) root.show("volume"); }
    }
    Connections {
        target: root.micAudio
        ignoreUnknownSignals: true
        function onVolumeChanged() { if (!root.quiet) root.show("mic"); }
        function onMutedChanged() { if (!root.quiet) root.show("mic"); }
    }

    Connections {
        target: Brightness
        function onValueChanged() { if (!root.quiet && !SidebarState.open) root.show("brightness"); }
    }
    Timer {
        interval: 1000
        repeat: true
        running: Prefs.osdEnabled && Prefs.osdBrightness && Brightness.available
        onTriggered: Brightness.refresh()
    }

    property bool _ledsRead: false
    Process {
        id: leds
        command: ["sh", "-c", 'for k in capslock numlock; do v=0; for f in /sys/class/leds/*::$k/brightness; do [ -r "$f" ] && [ "$(cat "$f")" -gt "$v" ] && v=$(cat "$f"); done; echo $k $v; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                let caps = root.capsOn, num = root.numOn;
                for (const l of lines) {
                    const f = l.trim().split(" ");
                    if (f[0] === "capslock") caps = f[1] === "1";
                    else if (f[0] === "numlock") num = f[1] === "1";
                }
                const capsChanged = caps !== root.capsOn;
                const numChanged = num !== root.numOn;
                root.capsOn = caps;
                root.numOn = num;
                if (root._ledsRead && !root.quiet) {
                    if (capsChanged) root.show("capslock");
                    else if (numChanged) root.show("numlock");
                }
                root._ledsRead = true;
            }
        }
    }
    Timer {
        interval: 500
        repeat: true
        running: Prefs.osdEnabled && Prefs.osdLocks
        onTriggered: if (!leds.running) leds.running = true
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "activelayout") return;
            const i = event.data.indexOf(",");
            const name = i >= 0 ? event.data.slice(i + 1) : event.data;
            const changed = name !== root.layoutName;
            root.layoutName = name;
            if (changed && !root.quiet) root.show("layout");
        }
    }

    function step(): real { return Math.max(1, Prefs.volumeStep) / 100; }

    IpcHandler {
        target: "osd"
        function volume(action: string): void {
            if (!root.audio) return;
            if (action === "up") root.audio.volume = Math.min(1, root.audio.volume + root.step());
            else if (action === "down") root.audio.volume = Math.max(0, root.audio.volume - root.step());
            else if (action === "mute") root.audio.muted = !root.audio.muted;
            root.show("volume");
        }
        function mic(action: string): void {
            if (!root.micAudio) return;
            if (action === "up") root.micAudio.volume = Math.min(1, root.micAudio.volume + root.step());
            else if (action === "down") root.micAudio.volume = Math.max(0, root.micAudio.volume - root.step());
            else if (action === "mute") root.micAudio.muted = !root.micAudio.muted;
            root.show("mic");
        }
        function brightness(action: string): void {
            if (!Brightness.available) return;
            if (action === "up") Brightness.set(Brightness.value + root.step());
            else if (action === "down") Brightness.set(Brightness.value - root.step());
            root.show("brightness");
        }
        function show(what: string): void {
            const ok = ["volume", "mic", "brightness", "capslock", "numlock", "layout"];
            root.show(ok.indexOf(what) >= 0 ? what : "volume");
        }
    }
}
