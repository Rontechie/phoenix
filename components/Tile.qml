import QtQuick
import qs.config
import qs.theme

Rectangle {
    property bool high: false

    color: high ? Theme.tileHigh : Theme.tile
    radius: Theme.radiusLg
    border.width: Config.glass ? 1 : 0
    border.color: Qt.alpha(Theme.outlineVariant, 0.45)
}
