import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            bottom: true
            right: true
        }
        margins {
            bottom: 8
            right: 12
        }
        implicitWidth: row.implicitWidth + 48
        implicitHeight: 76
        color: "transparent"
        WlrLayershell.namespace: "phoenix-status"

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        PwObjectTracker {
            objects: [Pipewire.defaultAudioSink]
        }

        readonly property var audio: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
        readonly property real volume: audio ? audio.volume : 0
        readonly property bool muted: audio ? audio.muted : false
        readonly property var battery: UPower.displayDevice
        readonly property real batteryPct: battery ? battery.percentage : 0
        readonly property bool charging: battery ? battery.state === UPowerDeviceState.Charging : false

        function volumeIcon() {
            if (muted || volume <= 0) return "volume_off";
            if (volume < 0.34) return "volume_mute";
            if (volume < 0.67) return "volume_down";
            return "volume_up";
        }

        function batteryIcon() {
            if (charging) return "battery_charging_full";
            if (batteryPct > 0.85) return "battery_full";
            if (batteryPct > 0.55) return "battery_5_bar";
            if (batteryPct > 0.30) return "battery_3_bar";
            if (batteryPct > 0.12) return "battery_1_bar";
            return "battery_alert";
        }

        Rectangle {
            id: pill
            anchors.centerIn: parent
            height: 60
            width: row.implicitWidth + 24
            radius: height / 2
            color: Theme.tileHigh
            border.width: Config.glass ? 1 : 0
            border.color: Qt.alpha(Theme.outlineVariant, 0.45)

            RowLayout {
                id: row
                anchors.centerIn: parent
                spacing: 14

                Item {
                    Layout.preferredWidth: volRow.implicitWidth
                    Layout.preferredHeight: 40

                    RowLayout {
                        id: volRow
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialIcon {
                            text: win.volumeIcon()
                            size: 22
                            fill: 1
                            color: win.muted ? Theme.m3onSurfaceVariant : Theme.m3onSurface
                        }
                        Text {
                            text: Math.round(win.volume * 100)
                            font.family: Theme.fontBody
                            font.pixelSize: 13
                            color: Theme.m3onSurface
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (win.audio) win.audio.muted = !win.audio.muted
                        onWheel: wheel => {
                            if (!win.audio) return;
                            const step = wheel.angleDelta.y > 0 ? 0.03 : -0.03;
                            win.audio.volume = Math.max(0, Math.min(1, win.audio.volume + step));
                        }
                    }
                }

                RowLayout {
                    visible: win.battery ? (win.battery.ready && win.battery.isLaptopBattery) : false
                    spacing: 4
                    MaterialIcon {
                        text: win.batteryIcon()
                        size: 22
                        fill: 1
                        color: win.batteryPct <= 0.12 && !win.charging ? Theme.tertiary : Theme.m3onSurface
                    }
                    Text {
                        text: Math.round(win.batteryPct * 100)
                        font.family: Theme.fontBody
                        font.pixelSize: 13
                        color: Theme.m3onSurface
                    }
                }

                Text {
                    text: Qt.formatDateTime(clock.date, "dd/MM")
                    font.family: Theme.fontBody
                    font.pixelSize: 13
                    color: Theme.m3onSurfaceVariant
                }

                Rectangle {
                    Layout.preferredWidth: timeText.implicitWidth + 24
                    Layout.preferredHeight: 38
                    radius: height / 2
                    color: Theme.primary

                    Text {
                        id: timeText
                        anchors.centerIn: parent
                        text: Qt.formatDateTime(clock.date, Config.use24h ? "HH:mm" : "h:mm AP")
                        font.family: Theme.fontDisplay
                        font.pixelSize: 15
                        font.weight: Font.Bold
                        color: Theme.m3onPrimary
                    }
                }
            }
        }
    }
}
