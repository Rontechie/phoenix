import QtQuick
import QtQuick.Layouts
import qs.components

RowBase {
    id: root
    property string value: ""
    property string placeholder: ""
    property bool password: false
    signal accepted(string v)

    onValueChanged: if (!field.focused) field.text = value
    Component.onCompleted: field.text = value

    below: [
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Field {
                id: field
                Layout.fillWidth: true
                placeholder: root.placeholder
                password: root.password
                onAccepted: v => root.accepted(v)
            }
            PillButton {
                icon: "check"
                size: 44
                toggled: field.text !== root.value
                onClicked: root.accepted(field.text)
            }
        }
    ]
}
