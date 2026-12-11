import QtQuick
import qs.modules.desktop
import qs.services
import qs.theme

Rectangle {
    id: root
    required property real size
    property real dockScale: 1
    property bool vertical: false

    readonly property bool wanted: Weather.ready
    readonly property real padL: 12 * dockScale
    readonly property real labelW: 80 * dockScale
    readonly property real gap: 8 * dockScale
    readonly property real glyphSize: size * 0.9
    readonly property real padR: 8 * dockScale
    implicitWidth: !wanted ? 0 : vertical ? size : padL + labelW + gap + temp.implicitWidth + gap + glyphSize + padR
    implicitHeight: wanted ? size : 0
    width: implicitWidth
    height: implicitHeight
    radius: Theme.r(18) * dockScale
    clip: true
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Theme.primaryContainer }
        GradientStop { position: 1; color: Theme.tertiaryContainer }
    }

    Column {
        visible: !root.vertical
        x: root.padL
        width: root.labelW
        anchors.verticalCenter: parent.verticalCenter
        Text {
            width: parent.width; elide: Text.ElideRight
            text: Weather.label
            color: Theme.m3onPrimaryContainer
            font.family: Theme.fontBody; font.pixelSize: root.size * 0.25; font.weight: Font.DemiBold
        }
        Text {
            width: parent.width; elide: Text.ElideRight
            text: Weather.place
            color: Qt.alpha(Theme.m3onPrimaryContainer, 0.8)
            font.family: Theme.fontBody; font.pixelSize: root.size * 0.21
        }
    }
    Text {
        id: temp
        x: root.vertical ? (root.width - width) / 2 : root.padL + root.labelW + root.gap
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(Weather.temp) + "°"
        color: Theme.m3onPrimaryContainer
        font.family: Theme.fontDisplay; font.pixelSize: root.size * (root.vertical ? 0.38 : 0.55); font.weight: Font.Light
    }
    WeatherGlyph {
        visible: !root.vertical
        x: root.width - width - root.padR
        anchors.verticalCenter: parent.verticalCenter
        size: root.glyphSize
    }
}
