import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Item {
    id: root
    property string title: ""
    default property alias content: body.data
    property int maxHeight: 520
    signal dismiss()

    opacity: 0
    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

    property real lift: 70
    Component.onCompleted: { opacity = 1; lift = 0; }
    Behavior on lift {
        SpringAnimation { spring: Theme.springStiffness; damping: Theme.springDamping; epsilon: 0.25 }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: Qt.alpha(Theme.background, 0.6)
        MouseArea {
            anchors.fill: parent
            onClicked: root.dismiss()
        }
    }

    Rectangle {
        id: card
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 12
        }
        implicitHeight: Math.min(root.maxHeight, col.implicitHeight + 32)
        height: implicitHeight
        radius: Theme.radiusLg
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.6)
        transform: Translate { y: root.lift }

        MouseArea { anchors.fill: parent }   

        ColumnLayout {
            id: col
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            SText {
                text: root.title
                font.family: Theme.fontDisplay
                font.pixelSize: 22
                font.weight: Font.Bold
            }
            ColumnLayout {
                id: body
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8
            }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                PillButton {
                    label: "Done"
                    toggled: true
                    size: 40
                    onClicked: root.dismiss()
                }
            }
        }
    }
}
