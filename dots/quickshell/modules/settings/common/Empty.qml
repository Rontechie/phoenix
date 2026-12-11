import QtQuick
import QtQuick.Layouts
import qs.components
import qs.theme

Rectangle {
    id: root
    property string icon: "inbox"
    property string text: ""
    property string subtext: ""

    Layout.fillWidth: true
    implicitHeight: 150
    radius: Theme.r(24)
    color: Theme.surfaceContainerHigh

    Column {
        anchors.centerIn: parent
        spacing: 6
        width: parent.width - 48

        MaterialIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.icon
            size: 40
            color: Theme.m3onSurfaceVariant
        }
        Body {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.text
            font.weight: Font.Medium
        }
        Body {
            visible: root.subtext !== ""
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            elide: Text.ElideNone
            text: root.subtext
            font.pixelSize: 12
            color: Theme.m3onSurfaceVariant
        }
    }
}
