import QtQuick
import qs.theme

Text {
    id: root
    property real fill: 0
    property int size: 24

    font.family: Theme.fontIcon
    font.pixelSize: size
    font.variableAxes: ({
        "FILL": fill,
        "opsz": Math.max(20, Math.min(48, size)),
        "wght": 400
    })
    color: Theme.m3onSurface
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on fill {
        NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic }
    }
}
