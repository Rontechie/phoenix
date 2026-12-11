import QtQuick
import qs.theme

Grid {
    id: root
    property string character: ""
    property color activeColor: Theme.m3onSurface
    property real dotSize: 2.4
    property real dotSpacing: 1.2
    readonly property var pattern: MatrixFont.pattern(character)

    columns: 3
    rows: 5
    spacing: dotSpacing

    Repeater {
        model: 15
        Rectangle {
            required property int index
            width: root.dotSize
            height: root.dotSize
            radius: width / 2
            color: root.pattern[index] === 1 ? root.activeColor : Qt.alpha(root.activeColor, 0.1)
        }
    }
}
