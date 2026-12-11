import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Tile {
    id: root
    implicitWidth: 332
    implicitHeight: 124

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 14

        ClippingRectangle {
            Layout.preferredWidth: 96
            Layout.preferredHeight: 96
            radius: Theme.radiusMd
            color: Theme.surfaceContainerHighest

            Image {
                anchors.fill: parent
                source: Media.art
                fillMode: Image.PreserveAspectCrop
                visible: Media.art !== ""
            }
            MaterialIcon {
                anchors.centerIn: parent
                visible: Media.art === ""
                text: "music_note"
                size: 36
                color: Theme.m3onSurfaceVariant
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: Media.active ? (Media.title || "Unknown title") : "Nothing playing"
                elide: Text.ElideRight
                font.family: Theme.fontDisplay
                font.pixelSize: 17
                font.weight: Font.Bold
                color: Theme.m3onSurface
            }
            Text {
                Layout.fillWidth: true
                text: Media.artist
                elide: Text.ElideRight
                font.family: Theme.fontBody
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                spacing: 8
                PillButton { icon: "skip_previous"; size: 38; onClicked: Media.previous() }
                PillButton {
                    icon: Media.playing ? "pause" : "play_arrow"
                    toggled: Media.playing
                    size: 38
                    implicitWidth: 56
                    onClicked: Media.toggle()
                }
                PillButton { icon: "skip_next"; size: 38; onClicked: Media.next() }
            }
        }
    }
}
