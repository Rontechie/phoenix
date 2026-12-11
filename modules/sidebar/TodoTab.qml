import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Item {
    id: root
    property bool showDone: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 6
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            Chip { label: "Unfinished (" + Todo.remaining + ")"; selected: !root.showDone; onClicked: root.showDone = false }
            Chip { label: "Done (" + (Todo.list.length - Todo.remaining) + ")"; selected: root.showDone; onClicked: root.showDone = true }
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            model: Todo.list.map((t, i) => ({ content: t.content, done: t.done, idx: i })).filter(t => t.done === root.showDone)
            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                implicitHeight: Math.max(44, label.implicitHeight + 16)
                radius: Theme.r(14)
                color: Theme.surfaceContainerHighest

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    spacing: 6
                    PillButton {
                        icon: modelData.done ? "check_circle" : "radio_button_unchecked"
                        size: 32
                        toggled: modelData.done
                        onClicked: Todo.setDone(modelData.idx, !modelData.done)
                    }
                    SText {
                        id: label
                        Layout.fillWidth: true
                        text: modelData.content
                        wrapMode: Text.Wrap
                        font.strikeout: modelData.done
                        color: modelData.done ? Theme.m3onSurfaceVariant : Theme.m3onSurface
                    }
                    PillButton {
                        icon: "delete"
                        size: 32
                        onClicked: Todo.remove(modelData.idx)
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                visible: list.count === 0
                spacing: 6
                MaterialIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.showDone ? "check_circle" : "checklist"
                    size: 44
                    color: Theme.m3onSurfaceVariant
                    opacity: 0.6
                }
                SText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.showDone ? "Nothing done yet" : "Nothing to do"
                    color: Theme.m3onSurfaceVariant
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 44
            radius: Theme.pill(height)
            color: Theme.surfaceContainerHighest
            border.width: input.activeFocus ? 2 : 0
            border.color: Theme.primary

            TextInput {
                id: input
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 52
                verticalAlignment: TextInput.AlignVCenter
                font.family: Theme.fontBody
                font.pixelSize: 14
                color: Theme.m3onSurface
                selectionColor: Theme.primary
                selectedTextColor: Theme.m3onPrimary
                clip: true
                onAccepted: {
                    Todo.add(text);
                    text = "";
                    root.showDone = false;
                }
                SText {
                    visible: input.text === ""
                    text: "Add a task"
                    color: Theme.m3onSurfaceVariant
                    opacity: input.activeFocus ? 0.6 : 1
                }
            }
            PillButton {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                icon: "add"
                size: 32
                toggled: true
                onClicked: input.accepted()
            }
        }
    }
}
