import QtQuick
import QtMultimedia

Item {
    id: root

    property url source
    property bool playing: true
    property string fill: "crop"          

    opacity: 0
    Behavior on opacity {
        NumberAnimation { duration: 500; easing.type: Easing.OutCubic }
    }

    onPlayingChanged: {
        if (playing) player.play();
        else player.pause();
    }

    MediaPlayer {
        id: player
        source: root.source
        videoOutput: out
        loops: MediaPlayer.Infinite
        onMediaStatusChanged: {
            if ((mediaStatus === MediaPlayer.LoadedMedia || mediaStatus === MediaPlayer.BufferedMedia) && root.playing)
                play();
        }
        onPlaybackStateChanged: {
            if (playbackState === MediaPlayer.PlayingState) reveal.restart();
        }
    }

    Timer {
        id: reveal
        interval: 250
        onTriggered: root.opacity = 1
    }

    VideoOutput {
        id: out
        anchors.fill: parent
        fillMode: root.fill === "fit" ? VideoOutput.PreserveAspectFit
                : root.fill === "stretch" ? VideoOutput.Stretch
                : VideoOutput.PreserveAspectCrop
    }
}
