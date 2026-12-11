import QtQuick
import Quickshell
import Quickshell.Io
import qs.components
import qs.modules.settings.common
import qs.services
import qs.theme

DashCard {
    id: root
    pad: 14

    readonly property string user: Quickshell.env("USER") || "user"
    readonly property real avatar: Math.min(height - pad * 2, 72)

    Row {
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: 14

        Rectangle {
            id: ring
            anchors.verticalCenter: parent.verticalCenter
            width: root.avatar
            height: width
            radius: width / 2
            color: Theme.primaryContainer

            FileView {
                id: faceFile
                path: Quickshell.env("HOME") + "/.face"
            }
            RoundedImage {
                id: face
                anchors.fill: parent
                radius: width / 2
                decodeWidth: 160
                source: faceFile.loaded ? "file://" + faceFile.path : ""
            }
            MaterialIcon {
                anchors.centerIn: parent
                visible: face.status !== Image.Ready
                text: "person"
                fill: 1
                size: parent.width * 0.55
                color: Theme.m3onPrimaryContainer
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - ring.width - 14
            spacing: 1
            Text {
                width: parent.width
                text: root.user
                elide: Text.ElideRight
                font.family: Theme.fontDisplay
                font.pixelSize: 20
                font.weight: Font.Bold
                color: root.contentColor
            }
            Text {
                width: parent.width
                text: SysInfo.hostname + (SysInfo.distro !== "" ? "  ·  " + SysInfo.distro : "")
                elide: Text.ElideRight
                font.family: Theme.fontBody
                font.pixelSize: 12
                color: root.mutedColor
            }
            Text {
                width: parent.width
                visible: SysInfo.uptime !== ""
                text: "Up " + SysInfo.uptime + (SysInfo.compositor !== "" ? "  ·  " + SysInfo.compositor : "")
                elide: Text.ElideRight
                font.family: Theme.fontBody
                font.pixelSize: 12
                color: root.mutedColor
            }
        }
    }
}
