import QtQuick
import qs.theme

Item {
    id: root
    property string label: ""
    property string hint: ""
    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 260
    implicitHeight: Math.max(44, textCol.implicitHeight + 10)

    Column {
        id: textCol
        anchors.left: parent.left
        anchors.right: sw.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            width: textCol.width
            text: root.label
            font.family: Theme.fontBody
            font.pixelSize: 14
            font.weight: Font.Medium
            color: Theme.m3onSurface
        }
        Text {
            visible: root.hint !== ""
            width: textCol.width
            text: root.hint
            wrapMode: Text.WordWrap
            font.family: Theme.fontBody
            font.pixelSize: 12
            color: Theme.m3onSurfaceVariant
        }
    }

    Toggle {
        id: sw
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        checked: root.checked
        onClicked: root.toggled(!root.checked)
    }
}
