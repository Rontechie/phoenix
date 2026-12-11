import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.components
import qs.theme

SideDialog {
    id: root
    title: "Bluetooth"

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices.values.slice().sort((a, b) =>
        (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

    function devIcon(name: string): string {
        const n = (name || "").toLowerCase();
        if (n.indexOf("head") >= 0) return "headphones";
        if (n.indexOf("keyboard") >= 0) return "keyboard";
        if (n.indexOf("mouse") >= 0) return "mouse";
        if (n.indexOf("phone") >= 0) return "smartphone";
        if (n.indexOf("gamepad") >= 0 || n.indexOf("joystick") >= 0) return "sports_esports";
        if (n.indexOf("computer") >= 0 || n.indexOf("laptop") >= 0) return "computer";
        if (n.indexOf("speaker") >= 0 || n.indexOf("audio") >= 0) return "speaker";
        return "bluetooth";
    }

    Component.onCompleted: {
        if (adapter && adapter.enabled) adapter.discovering = true;
    }
    Component.onDestruction: {
        if (adapter) adapter.discovering = false;
    }

    SwitchRow {
        Layout.fillWidth: true
        label: "Bluetooth"
        hint: root.adapter && root.adapter.discovering ? "Searching for devices…" : ""
        checked: root.adapter ? root.adapter.enabled : false
        onToggled: value => {
            if (!root.adapter) return;
            root.adapter.enabled = value;
            root.adapter.discovering = value;
        }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(80, Math.min(300, contentHeight))
        clip: true
        spacing: 4
        visible: root.adapter !== null && root.adapter.enabled
        model: root.devices
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: row
            required property var modelData
            width: ListView.view.width
            height: 56
            radius: Theme.r(16)
            color: modelData.connected ? Theme.secondaryContainer : Theme.surfaceContainerHighest

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.hover : "transparent")
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 12
                MaterialIcon {
                    text: root.devIcon(row.modelData.icon + " " + row.modelData.name)
                    size: 24
                    color: row.modelData.connected ? Theme.m3onSecondaryContainer : Theme.m3onSurfaceVariant
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    SText {
                        Layout.fillWidth: true
                        text: row.modelData.name
                        elide: Text.ElideRight
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: row.modelData.connected ? Theme.m3onSecondaryContainer : Theme.m3onSurface
                    }
                    SText {
                        Layout.fillWidth: true
                        text: row.modelData.pairing ? "Pairing…"
                            : row.modelData.connected ? "Connected" + (row.modelData.batteryAvailable ? " · " + Math.round(row.modelData.battery * 100) + "%" : "")
                            : row.modelData.paired ? "Paired" : "Tap to pair"
                        elide: Text.ElideRight
                        font.pixelSize: 11
                        color: Theme.m3onSurfaceVariant
                    }
                }
                PillButton {
                    visible: row.modelData.paired
                    icon: "delete"
                    size: 32
                    onClicked: row.modelData.forget()
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                anchors.rightMargin: row.modelData.paired ? 52 : 0
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const d = row.modelData;
                    if (d.connected) d.disconnect();
                    else if (d.paired) d.connect();
                    else d.pair();
                }
            }
        }
        SText {
            anchors.centerIn: parent
            visible: list.count === 0
            text: "No devices found"
            color: Theme.m3onSurfaceVariant
        }
    }
}
