import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services
import qs.theme

SideDialog {
    id: root
    property bool isSink: true
    title: isSink ? "Audio output" : "Audio input"

    readonly property var devices: isSink ? Audio.sinks : Audio.sources
    readonly property var current: isSink ? Audio.sink : Audio.source
    readonly property var apps: Audio.nodes.filter(n => n.audio && n.isStream && n.isSink === root.isSink)

    SText {
        text: "Applications"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: Theme.m3onSurfaceVariant
    }
    ListView {
        id: appList
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(60, Math.min(200, contentHeight))
        clip: true
        spacing: 4
        model: root.apps
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: appRow
            required property var modelData
            width: ListView.view.width
            height: 64
            radius: Theme.r(14)
            color: Theme.surfaceContainerHighest
            readonly property string iconName: Audio.streamIcon(modelData)
            readonly property string iconSrc: iconName !== "" ? Quickshell.iconPath(iconName, true) : ""

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10
                Item {
                    implicitWidth: 32
                    implicitHeight: 32
                    Image {
                        id: appImg
                        anchors.fill: parent
                        source: appRow.iconSrc
                        sourceSize: Qt.size(64, 64)
                        visible: status === Image.Ready
                    }
                    MaterialIcon {
                        anchors.centerIn: parent
                        visible: appImg.status !== Image.Ready
                        text: "graphic_eq"
                        size: 24
                        color: Theme.m3onSurfaceVariant
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    SText {
                        Layout.fillWidth: true
                        text: Audio.streamName(appRow.modelData)
                        elide: Text.ElideRight
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    Slider {
                        Layout.fillWidth: true
                        implicitHeight: 32
                        value: appRow.modelData.audio ? appRow.modelData.audio.volume : 0
                        onMoved: v => Audio.setVolume(appRow.modelData, v)
                    }
                }
            }
        }
        SText {
            anchors.centerIn: parent
            visible: appList.count === 0
            text: "No applications"
            color: Theme.m3onSurfaceVariant
        }
    }

    SText {
        text: root.isSink ? "Output device" : "Input device"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: Theme.m3onSurfaceVariant
    }
    ListView {
        id: devList
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(48, Math.min(160, contentHeight))
        clip: true
        spacing: 4
        model: root.devices
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: devRow
            required property var modelData
            readonly property bool isDefault: root.current !== null && modelData.id === root.current.id
            width: ListView.view.width
            height: 44
            radius: Theme.pill(height)
            color: isDefault ? Theme.secondaryContainer : Theme.surfaceContainerHighest

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: devMouse.pressed ? Theme.pressed : (devMouse.containsMouse ? Theme.hover : "transparent")
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10
                MaterialIcon {
                    text: devRow.isDefault ? "radio_button_checked" : "radio_button_unchecked"
                    size: 20
                    color: devRow.isDefault ? Theme.primary : Theme.m3onSurfaceVariant
                }
                SText {
                    Layout.fillWidth: true
                    text: Audio.deviceName(devRow.modelData)
                    elide: Text.ElideRight
                    font.pixelSize: 13
                    color: devRow.isDefault ? Theme.m3onSecondaryContainer : Theme.m3onSurface
                }
            }
            MouseArea {
                id: devMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.isSink ? Audio.makeDefaultSink(devRow.modelData) : Audio.makeDefaultSource(devRow.modelData)
            }
        }
    }
}
