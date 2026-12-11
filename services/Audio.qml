pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var nodes: Pipewire.nodes.values
    readonly property var sinks: nodes.filter(n => n.audio && !n.isStream && n.isSink)
    readonly property var sources: nodes.filter(n => n.audio && !n.isStream && !n.isSink)
    readonly property var streams: nodes.filter(n => n.audio && n.isStream && n.isSink)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    PwObjectTracker { objects: Pipewire.nodes.values }

    function deviceName(n): string {
        return n ? (n.nickname || n.description || n.name || "Unknown") : "None";
    }
    function streamName(n): string {
        if (!n) return "";
        const p = n.properties || ({});
        return p["application.name"] || p["node.name"] || n.nickname || n.name || "App";
    }
    function streamDetail(n): string {
        const p = n && n.properties ? n.properties : ({});
        return p["media.name"] || "";
    }
    function streamIcon(n): string {
        const p = n && n.properties ? n.properties : ({});
        return p["application.icon-name"] || "";
    }

    function setVolume(n, v: real): void { if (n && n.audio) n.audio.volume = Math.max(0, Math.min(1, v)); }
    function setMuted(n, m: bool): void { if (n && n.audio) n.audio.muted = m; }
    function makeDefaultSink(n): void { Pipewire.preferredDefaultAudioSink = n; }
    function makeDefaultSource(n): void { Pipewire.preferredDefaultAudioSource = n; }

    function volumeIcon(v: real, muted: bool): string {
        if (muted || v <= 0) return "volume_off";
        if (v < 0.34) return "volume_mute";
        if (v < 0.67) return "volume_down";
        return "volume_up";
    }
}
