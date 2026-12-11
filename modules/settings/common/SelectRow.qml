import QtQuick
import QtQuick.Layouts
import qs.components

RowBase {
    id: root
    property var options: []
    property var current
    signal picked(var value)

    below: [
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: root.options

                Chip {
                    required property var modelData
                    label: modelData.label
                    selected: root.current === modelData.value
                    onClicked: root.picked(modelData.value)
                }
            }
        }
    ]
}
