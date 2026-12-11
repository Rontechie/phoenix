import QtQuick
import qs.theme

Item {
    id: root
    property var widget

    implicitWidth: col.implicitWidth
    implicitHeight: col.implicitHeight

    Column {
        id: col
        spacing: -2

        Text {
            anchors.left: parent.left
            text: root.widget.timeAmPm
            font.family: Theme.fontBody
            font.pixelSize: root.widget.s(15)
            font.weight: Font.Black
            color: Theme.primary
        }
        Text {
            visible: root.widget.showDate
            anchors.left: parent.left
            text: root.widget.dateStr
            font.family: Theme.fontBody
            font.pixelSize: root.widget.s(10)
            font.weight: Font.Bold
            color: Theme.m3onSurfaceVariant
        }
    }
}
