import QtQuick
import qs.components
import qs.theme

RowBase {
    id: root
    property int value: 0
    property int from: 0
    property int to: 100
    property int stepSize: 1
    property string suffix: ""
    signal moved(int v)

    PillButton {
        icon: "remove"
        size: 36
        enabled: root.value > root.from
        opacity: enabled ? 1 : 0.4
        onClicked: root.moved(Math.max(root.from, root.value - root.stepSize))
    }
    Body {
        width: 56
        height: 36
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.value + root.suffix
        font.family: Theme.fontDisplay
        font.pixelSize: 16
        font.weight: Font.Bold
    }
    PillButton {
        icon: "add"
        size: 36
        enabled: root.value < root.to
        opacity: enabled ? 1 : 0.4
        onClicked: root.moved(Math.min(root.to, root.value + root.stepSize))
    }
}
