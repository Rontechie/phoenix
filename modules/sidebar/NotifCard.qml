import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    required property var item
    property bool popup: false

    readonly property bool critical: item.urgency === 2
    readonly property string iconSrc: {
        if (item.image !== "") return item.image;
        const i = item.appIcon;
        if (i === "") return "";
        if (i.startsWith("/")) return "file://" + i;
        return Quickshell.iconPath(i, true);
    }

    implicitHeight: col.implicitHeight + 24
    radius: Theme.r(20)
    color: Theme.surfaceContainerHigh
    border.width: critical ? 2 : 0
    border.color: Theme.error

    MouseArea {
        anchors.fill: parent
        onClicked: if (root.popup) Notifs.closePopup(root.item.id)
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 40
            implicitHeight: 40
            radius: Theme.r(12)
            color: root.critical ? Theme.error : Theme.primaryContainer

            MaterialIcon {
                anchors.centerIn: parent
                visible: img.status !== Image.Ready
                text: root.critical ? "priority_high" : "notifications"
                size: 22
                color: root.critical ? Theme.m3onError : Theme.m3onPrimaryContainer
            }
            Image {
                id: img
                anchors.fill: parent
                anchors.margins: 4
                source: root.iconSrc
                sourceSize: Qt.size(80, 80)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                visible: status === Image.Ready
            }
        }

        ColumnLayout {
            id: col
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                SText {
                    Layout.fillWidth: true
                    text: root.item.appName + "  ·  " + Qt.formatDateTime(new Date(root.item.time), "hh:mm")
                    elide: Text.ElideRight
                    font.pixelSize: 11
                    color: Theme.m3onSurfaceVariant
                }
                PillButton {
                    icon: "close"
                    size: 26
                    onClicked: {
                        if (root.popup) Notifs.closePopup(root.item.id);
                        else Notifs.discard(root.item.id);
                    }
                }
            }
            SText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.item.summary
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.weight: Font.DemiBold
            }
            SText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.item.body
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.popup ? 3 : 6
                elide: Text.ElideRight
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
                linkColor: Theme.primary
                onLinkActivated: link => Qt.openUrlExternally(link)
            }
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                visible: root.item.actions.length > 0
                spacing: 6
                Repeater {
                    model: root.item.actions
                    Chip {
                        required property var modelData
                        label: modelData.text
                        selected: true
                        onClicked: Notifs.invoke(root.item.id, modelData.identifier)
                    }
                }
            }
        }
    }
}
