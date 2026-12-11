import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    required property real dockScale
    property real size: 40
    property bool vertical: false

    readonly property bool wanted: Media.active
    readonly property real h: (size + 8) * dockScale
    implicitWidth: !wanted ? 0 : vertical ? h : 232 * dockScale
    implicitHeight: !wanted ? 0 : vertical ? h * 2 : h
    width: implicitWidth
    height: implicitHeight
    radius: Theme.r(18) * dockScale

    ColorQuantizer { id: quant; source: Media.art; depth: 0; rescaleSize: 64 }
    readonly property color accent: quant.colors.length > 0 ? quant.colors[0] : Theme.primary
    color: Qt.tint(Theme.secondaryContainer, Qt.alpha(accent, 0.35))
    Behavior on color { ColorAnimation { duration: Theme.durMed } }

    ClippingRectangle {
        id: cover
        x: (root.h - width) / 2
        y: (root.h - height) / 2
        width: root.h - 10 * root.dockScale
        height: width
        radius: Theme.r(13) * root.dockScale
        color: Theme.surfaceContainerHighest
        MaterialIcon { anchors.centerIn: parent; text: "music_note"; size: parent.width * 0.5; color: Theme.m3onSurfaceVariant }
        Image { anchors.fill: parent; source: Media.art; fillMode: Image.PreserveAspectCrop; asynchronous: true }
    }
    Column {
        visible: !root.vertical
        anchors { left: cover.right; right: play.left; margins: 8 * root.dockScale; verticalCenter: parent.verticalCenter }
        Text {
            width: parent.width
            text: Media.title || "Unknown"
            elide: Text.ElideRight
            color: Theme.m3onSurface
            font.family: Theme.fontBody
            font.pixelSize: 12 * root.dockScale
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            text: Media.artist
            elide: Text.ElideRight
            color: Theme.m3onSurfaceVariant
            font.family: Theme.fontBody
            font.pixelSize: 10.5 * root.dockScale
        }
    }
    component Control: Rectangle {
        id: ctl
        property string symbol
        signal clicked()
        height: width
        scale: m.pressed ? 0.9 : m.containsMouse ? 1.06 : 1
        Behavior on scale { NumberAnimation { duration: 120 } }
        MaterialIcon { anchors.centerIn: parent; text: ctl.symbol; fill: 1; size: ctl.width * 0.6; color: ctl.color.a > 0 ? Theme.m3onPrimary : Theme.m3onSurface }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ctl.clicked() }
    }
    Control {
        id: play
        width: 32 * root.dockScale
        x: root.vertical ? (root.width - width) / 2 : root.width - width - next.width - 8 * root.dockScale
        y: root.vertical ? root.h + (root.h - height) / 2 : (root.height - height) / 2
        radius: Media.playing ? Theme.r(10) * root.dockScale : width / 2
        Behavior on radius { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutQuint } }
        color: Theme.primary
        symbol: Media.playing ? "pause" : "play_arrow"
        onClicked: Media.toggle()
    }
    Control {
        id: next
        visible: !root.vertical
        width: 26 * root.dockScale
        x: root.width - width - 5 * root.dockScale
        anchors.verticalCenter: parent.verticalCenter
        radius: width / 2
        color: "transparent"
        symbol: "skip_next"
        onClicked: Media.next()
    }
}
