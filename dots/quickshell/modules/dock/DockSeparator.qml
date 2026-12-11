import QtQuick
import qs.theme

Rectangle {
    required property real dockScale
    required property real iconSize

    property bool horizontal: true
    property real spacer: -1   

    width: spacer >= 0 && horizontal ? spacer : (horizontal ? 3 : iconSize * 0.7) * dockScale
    height: spacer >= 0 && !horizontal ? spacer : (horizontal ? iconSize * 0.7 : 3) * dockScale
    radius: Math.min(width, height) / 2
    color: spacer >= 0 ? "transparent" : Theme.outlineVariant
}
