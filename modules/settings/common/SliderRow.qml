import QtQuick
import QtQuick.Layouts
import qs.components
import qs.theme

RowBase {
    id: root
    property real value: 0
    property real from: 0
    property real to: 1
    property string valueLabel: ""
    signal moved(real v)

    Body {
        visible: root.valueLabel !== ""
        text: root.valueLabel
        font.pixelSize: 13
        color: Theme.m3onSurfaceVariant
        anchors.verticalCenter: parent.verticalCenter
    }

    below: [
        Slider {
            Layout.fillWidth: true
            value: root.value
            from: root.from
            to: root.to
            onMoved: v => root.moved(v)
        }
    ]
}
