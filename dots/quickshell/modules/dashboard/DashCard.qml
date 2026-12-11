import QtQuick
import qs.theme

Rectangle {
    id: root
    property bool tinted: false
    property color tintColor: Theme.primaryContainer
    property color contentOnTint: Theme.m3onPrimaryContainer
    property real pad: 14

    readonly property color contentColor: tinted ? contentOnTint : Theme.m3onSurface
    readonly property color mutedColor: Qt.alpha(contentColor, 0.72)
    readonly property color accentColor: tinted ? contentOnTint : Theme.primary
    readonly property color chipColor: tinted ? Qt.alpha(contentOnTint, 0.14) : Theme.surfaceContainerHighest

    property real hoverScale: 1.04
    scale: hov.hovered ? hoverScale : 1
    Behavior on scale { SpringAnimation { spring: 4; damping: 0.22; epsilon: 0.0008 } }
    HoverHandler { id: hov }

    radius: Theme.r(24)
    color: tinted ? tintColor : Theme.surfaceContainer
    clip: true
}
