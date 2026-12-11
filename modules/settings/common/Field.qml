import QtQuick
import qs.components
import qs.theme

Rectangle {
    id: root
    property alias text: input.text
    property string placeholder: ""
    property bool password: false
    property bool error: false
    property string icon: ""
    property bool placeholderWhenFocused: false
    readonly property bool focused: input.activeFocus
    signal accepted(string value)

    implicitHeight: 44
    implicitWidth: 220
    radius: Theme.r(14)
    color: Theme.surfaceContainerHighest
    border.width: input.activeFocus || error ? 2 : 0
    border.color: error ? Theme.error : Theme.primary

    Behavior on border.width { NumberAnimation { duration: Theme.durFast } }

    function focusField() { input.forceActiveFocus(); }

    MaterialIcon {
        visible: root.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        size: 22
        color: Theme.m3onSurfaceVariant
    }

    Body {
        anchors.fill: input
        visible: input.text === "" && (root.placeholderWhenFocused || !input.activeFocus)
        text: root.placeholder
        color: Theme.m3onSurfaceVariant
        verticalAlignment: Text.AlignVCenter
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: root.icon !== "" ? 50 : 14
        anchors.rightMargin: 14
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        selectByMouse: true
        echoMode: root.password ? TextInput.Password : TextInput.Normal
        font.family: Theme.fontBody
        font.pixelSize: 14
        color: Theme.m3onSurface
        selectionColor: Theme.primaryContainer
        selectedTextColor: Theme.m3onPrimaryContainer
        onAccepted: root.accepted(text)
    }
}
