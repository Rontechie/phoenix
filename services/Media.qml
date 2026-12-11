pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.config

Singleton {
    id: root

    readonly property var player: {
        const list = Mpris.players.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i].isPlaying)
                return list[i];
        }
        if (Prefs.defaultPlayer !== "") {
            for (let i = 0; i < list.length; i++) {
                if (list[i].identity === Prefs.defaultPlayer)
                    return list[i];
            }
        }
        return list.length > 0 ? list[0] : null;
    }

    readonly property bool active: player !== null
    readonly property bool playing: player ? player.isPlaying : false
    readonly property string title: player && player.trackTitle ? player.trackTitle : ""
    readonly property string artist: player && player.trackArtist ? player.trackArtist : ""
    readonly property string art: player && player.trackArtUrl ? player.trackArtUrl : ""

    readonly property string identity: player && player.identity ? player.identity : ""
    readonly property bool canNext: player ? player.canGoNext : false
    readonly property bool canPrevious: player ? player.canGoPrevious : false

    property int tracking: 0
    readonly property real position: player ? player.position : 0
    readonly property real length: player ? player.length : 0
    readonly property bool canSeek: player ? (player.canSeek && player.positionSupported && player.lengthSupported && player.length > 0) : false
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0
    readonly property bool shuffleSupported: player ? player.shuffleSupported : false
    readonly property bool shuffle: shuffleSupported ? player.shuffle : false
    readonly property bool loopSupported: player ? player.loopSupported : false
    readonly property int loop: loopSupported ? player.loopState : MprisLoopState.None

    Timer {
        interval: 500
        repeat: true
        running: root.tracking > 0 && root.playing && root.player !== null
        triggeredOnStart: true
        onTriggered: root.player.positionChanged()
    }

    function seekTo(frac) { if (canSeek) player.position = Math.max(0, Math.min(1, frac)) * player.length; }
    function toggleShuffle() { if (shuffleSupported) player.shuffle = !player.shuffle; }
    function cycleLoop() {
        if (!loopSupported) return;
        player.loopState = loop === MprisLoopState.None ? MprisLoopState.Playlist
            : loop === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None;
    }

    function toggle() { if (player) player.togglePlaying(); }
    function next() { if (player) player.next(); }
    function previous() { if (player) player.previous(); }
}
