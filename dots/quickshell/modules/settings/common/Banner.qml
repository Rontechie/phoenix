import QtQuick
import QtQuick.Layouts
import qs.components
import qs.theme

Rectangle {
    id: root
    property string text: ""
    property string icon: "error"
    property bool isError: true

    Layout.fillWidth: true
    visible: text !== ""
    implicitHeight: visible ? row.implicitHeight + 24 : 0
    radius: Theme.r(18)
    color: isError ? Qt.alpha(Theme.error, 0.18) : Theme.tertiaryContainer

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        MaterialIcon {
            text: root.icon
            size: 22
            color: root.isError ? Theme.error : Theme.m3onTertiaryContainer
        }
        Body {
            Layout.fillWidth: true
            text: root.text
            wrapMode: Text.WordWrap
            elide: Text.ElideNone
            font.pixelSize: 13
        }
    }
}
