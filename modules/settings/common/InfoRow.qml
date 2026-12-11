import QtQuick
import qs.theme

RowBase {
    id: root
    property string value: ""
    property int maxValueWidth: 360

    Body {
        text: root.value
        width: Math.min(implicitWidth, root.maxValueWidth)
        horizontalAlignment: Text.AlignRight
        color: Theme.m3onSurfaceVariant
        anchors.verticalCenter: parent.verticalCenter
    }
}
