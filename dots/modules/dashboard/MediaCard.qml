import QtQuick
import QtQuick.Layouts
import qs.components
import qs.modules.settings.common
import qs.services
import qs.theme

DashCard {
    id: root
    pad: 12
    hoverScale: 1.012

    readonly property var player: Media.player
    readonly property real length: player && player.lengthSupported ? player.length : 0
    readonly property real position: player && player.positionSupported ? player.position : 0
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    function fmt(sec) {
        const s = Math.max(0, Math.floor(sec));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.visible && Media.playing && root.player && root.player.positionSupported
        onTriggered: root.player.positionChanged()
    }

    RowLayout {
        anchors.centerIn: parent
        visible: !Media.active
        spacing: 10
        MaterialIcon { text: "music_off"; size: 26; color: Theme.m3onSurfaceVariant }
        Text {
            text: "Nothing playing"
            font.family: Theme.fontBody
            font.pixelSize: 15
            color: Theme.m3onSurfaceVariant
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: 14
        visible: Media.active

        Rectangle {
            Layout.preferredWidth: root.height - root.pad * 2
            Layout.preferredHeight: Layout.preferredWidth
            radius: Theme.r(16)
            color: Theme.secondaryContainer
            scale: Media.playing ? 1 : 0.94
            Behavior on scale { SpringAnimation { spring: Theme.springStiffness; damping: Theme.springDamping; epsilon: 0.002 } }
            RoundedImage {
                anchors.fill: parent
                radius: Theme.r(16)
                decodeWidth: 240
                source: Media.art
            }
            MaterialIcon {
                anchors.centerIn: parent
                visible: Media.art === ""
                text: "music_note"
                fill: 1
                size: 30
                color: Theme.m3onSecondaryContainer
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: Media.title !== "" ? Media.title : "Unknown"
                elide: Text.ElideRight
                font.family: Theme.fontDisplay
                font.pixelSize: 17
                font.weight: Font.Bold
                color: Theme.m3onSurface
            }
            Text {
                Layout.fillWidth: true
                visible: Media.artist !== ""
                text: Media.artist
                elide: Text.ElideRight
                font.family: Theme.fontBody
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 8
                visible: root.length > 0
                Text {
                    text: root.fmt(root.position)
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                    color: Theme.m3onSurfaceVariant
                }
                Rectangle {
                    id: bar
                    Layout.fillWidth: true
                    implicitHeight: 6
                    radius: 3
                    color: Theme.surfaceContainerHighest
                    Rectangle {
                        height: parent.height
                        radius: 3
                        width: parent.width * root.progress
                        color: Theme.primary
                        Behavior on width { NumberAnimation { duration: 900; easing.type: Easing.Linear } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        anchors.topMargin: -8
                        anchors.bottomMargin: -8
                        enabled: root.player && root.player.canSeek
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => root.player.position = root.length * Math.max(0, Math.min(1, mouse.x / width))
                    }
                }
                Text {
                    text: root.fmt(root.length)
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                    color: Theme.m3onSurfaceVariant
                }
            }
        }

        Row {
            Layout.alignment: Qt.AlignVCenter
            spacing: 6
            PillButton { icon: "skip_previous"; size: 44; onClicked: Media.previous() }
            PillButton { icon: Media.playing ? "pause" : "play_arrow"; size: 52; toggled: true; onClicked: Media.toggle() }
            PillButton { icon: "skip_next"; size: 44; onClicked: Media.next() }
        }
    }
}
