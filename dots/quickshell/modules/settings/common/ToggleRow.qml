import QtQuick
import qs.components

RowBase {
    id: root
    property bool checked: false
    signal toggled(bool value)

    clickable: true
    onClicked: root.toggled(!root.checked)

    Toggle {
        checked: root.checked
        onClicked: root.toggled(!root.checked)
    }
}
