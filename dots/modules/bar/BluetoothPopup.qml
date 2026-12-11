import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.components
import qs.config
import qs.services
import qs.theme

HoverBody {
    id: popup

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool hasAdapter: adapter !== null
    readonly property bool on: hasAdapter && adapter.enabled
    readonly property var connected: on ? Bluetooth.devices.values.filter(d => d.connected) : []
    readonly property int pairedCount: on ? Bluetooth.devices.values.filter(d => d.paired).length : 0

    function deviceIcon(name: string): string {
        const n = (name || "").toLowerCase();
        if (n.indexOf("headset") >= 0 || n.indexOf("headphone") >= 0) return "headphones";
        if (n.indexOf("audio") >= 0 || n.indexOf("speaker") >= 0) return "speaker";
        if (n.indexOf("mouse") >= 0) return "mouse";
        if (n.indexOf("keyboard") >= 0) return "keyboard";
        if (n.indexOf("gaming") >= 0 || n.indexOf("joystick") >= 0 || n.indexOf("gamepad") >= 0) return "sports_esports";
        if (n.indexOf("phone") >= 0) return "smartphone";
        if (n.indexOf("watch") >= 0) return "watch";
        if (n.indexOf("computer") >= 0 || n.indexOf("laptop") >= 0) return "computer";
        if (n.indexOf("printer") >= 0) return "print";
        if (n.indexOf("camera") >= 0) return "photo_camera";
        return "bluetooth";
    }

    wantWidth: 320
    cardHeight: body.implicitHeight + 32

    Rectangle {
        visible: !popup.notch
        anchors.fill: parent
        radius: Theme.r(26)
        color: popup.cardFill
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.8)
    }

    ColumnLayout {
        id: body
        x: 16
        y: 16
        width: popup.cardWidth - 32
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 46
                Layout.preferredHeight: 46
                radius: width / 2
                color: popup.connected.length > 0 ? Theme.primaryContainer : Theme.surfaceContainerHighest
                MaterialIcon {
                    anchors.centerIn: parent
                    text: !popup.on ? "bluetooth_disabled" : popup.connected.length > 0 ? "bluetooth_connected" : "bluetooth"
                    size: 26
                    fill: 1
                    color: popup.connected.length > 0 ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    Layout.fillWidth: true
                    text: "Bluetooth"
                    elide: Text.ElideRight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurface
                }
                Text {
                    Layout.fillWidth: true
                    text: !popup.hasAdapter ? "No Bluetooth adapter"
                        : !popup.on ? "Off"
                        : popup.connected.length > 0 ? popup.connected.length + (popup.connected.length === 1 ? " device connected" : " devices connected")
                        : "On · nothing connected"
                    elide: Text.ElideRight
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
            }
            Toggle {
                visible: popup.hasAdapter
                checked: popup.on
                onClicked: popup.adapter.enabled = !popup.adapter.enabled
            }
        }

        ColumnLayout {
            visible: popup.on && popup.connected.length > 0
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: popup.connected

                Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool hasBat: modelData.batteryAvailable
                    readonly property int batPct: Math.round(Math.max(0, Math.min(1, modelData.battery)) * 100)

                    Layout.fillWidth: true
                    Layout.preferredHeight: 52
                    radius: Theme.r(16)
                    color: Theme.surfaceContainerHighest

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 12

                        MaterialIcon {
                            text: popup.deviceIcon(row.modelData.icon)
                            size: 24
                            fill: 1
                            color: Theme.primary
                        }
                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            elide: Text.ElideRight
                            font.family: Theme.fontBody
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: Theme.m3onSurface
                        }
                        Row {
                            visible: row.hasBat
                            spacing: 4
                            Layout.alignment: Qt.AlignVCenter
                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.batPct > 85 ? "battery_full" : row.batPct > 55 ? "battery_5_bar"
                                    : row.batPct > 30 ? "battery_3_bar" : row.batPct > 12 ? "battery_1_bar" : "battery_alert"
                                size: 18
                                fill: 1
                                color: row.batPct <= 15 ? Theme.tertiary : Theme.m3onSurfaceVariant
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.batPct + "%"
                                font.family: Theme.fontBody
                                font.pixelSize: 13
                                font.weight: Font.Medium
                                color: Theme.m3onSurface
                            }
                        }
                    }
                }
            }
        }

        Text {
            visible: popup.on && popup.connected.length === 0
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            font.family: Theme.fontBody
            font.pixelSize: 12
            color: Theme.m3onSurfaceVariant
            text: popup.pairedCount > 0
                ? popup.pairedCount + (popup.pairedCount === 1 ? " paired device is" : " paired devices are") + " not connected right now"
                : "No paired devices yet. Pair one in Settings."
        }
    }
}
