import QtQuick
import QtQuick.Layouts
import qs.theme

Item {
    id: root
    property string text: ""
    property bool first: false

    Layout.fillWidth: true
    Layout.topMargin: first ? 0 : 22
    implicitHeight: label.implicitHeight + 14

    Body {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 4
        text: root.text
        font.family: Theme.fontDisplay
        font.pixelSize: 14
        font.weight: Font.Bold
        font.letterSpacing: 0.4
        color: Theme.primary
    }
}
