import QtQuick
import qs.components
import qs.theme

RowBase {
    id: root
    property string value: ""

    clickable: true

    Body {
        visible: root.value !== ""
        text: root.value
        font.pixelSize: 13
        color: Theme.m3onSurfaceVariant
        anchors.verticalCenter: parent.verticalCenter
    }
    MaterialIcon {
        text: "chevron_right"
        size: 24
        color: Theme.m3onSurfaceVariant
        anchors.verticalCenter: parent.verticalCenter
    }
}
