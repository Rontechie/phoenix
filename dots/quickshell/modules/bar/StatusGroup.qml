import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services
import qs.services
import qs.theme

Capsule {
    id: root
    clickable: true
    onClicked: SidebarState.toggle()
    pad: Prefs.barSegments ? 0 : 12
    spacing: Prefs.barSegments ? Prefs.barSegmentGap : 12
    color: Prefs.barSegments ? "transparent" : Config.fade(Theme.surfaceContainerHighest, Prefs.barCapsules ? Prefs.barCapsuleOpacity : 0)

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
    readonly property bool batteryOn: Prefs.showBattery && (battery ? (battery.ready && battery.isLaptopBattery) : false)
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

    Segment {
        visible: Prefs.showVolume
      Item {
        Layout.preferredWidth: volRow.implicitWidth
        Layout.preferredHeight: 32

        RowLayout {
            id: volRow
            anchors.centerIn: parent
            spacing: 4
            MaterialIcon {
                text: root.volumeIcon()
                size: 20
                fill: 1
                color: root.muted ? Theme.m3onSurfaceVariant : Theme.m3onSurface
            }
            Text {
                visible: Prefs.showVolumePercent
                text: Math.round(root.volume * 100)
                font.family: Theme.fontBody
                font.pixelSize: 13 * Prefs.barFontScale
                font.weight: Prefs.barFontWeight
                color: Theme.m3onSurface
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) {
                    if (root.audio) root.audio.muted = !root.audio.muted;
                } else {
                    SidebarState.toggle();
                }
            }
            onWheel: wheel => {
                if (!root.audio) return;
                const inc = Math.max(1, Prefs.volumeStep) / 100;
                const step = wheel.angleDelta.y > 0 ? inc : -inc;
                root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + step));
            }
        }
      }
    }

    Segment {
      visible: Prefs.phoneStatus
      Loader {
        active: Prefs.phoneStatus
        sourceComponent: PhoneStatus {}
      }
    }

    Segment {
      visible: root.batteryOn && !Prefs.phoneStatus && Prefs.batteryStyle === "default"
      clickable: Prefs.dashOnClick
      onClicked: DashboardState.toggle()
      RowLayout {
        spacing: 4
        MaterialIcon {
            text: root.batteryIcon()
            size: 20
            fill: 1
            color: root.batteryPct <= 0.12 && !root.charging ? Theme.tertiary : Theme.m3onSurface
        }
        Text {
            visible: Prefs.showBatteryPercent
            text: Math.round(root.batteryPct * 100)
            font.family: Theme.fontBody
            font.pixelSize: 13 * Prefs.barFontScale
            font.weight: Prefs.barFontWeight
            color: Theme.m3onSurface
        }
      }
    }

    Segment {
      id: segBattery
      clickable: Prefs.dashOnClick
      onClicked: DashboardState.toggle()
      visible: root.batteryOn && !Prefs.phoneStatus && Prefs.batteryStyle !== "default"
      filled: Prefs.batteryStyle === "text" ? Prefs.barSegments : false
      pad: Prefs.batteryStyle === "text" && Prefs.barSegments ? 10 : 0
      BatteryFace {
        style: Prefs.batteryStyle === "default" ? "classic" : Prefs.batteryStyle
        level: root.batteryPct
        charging: root.battery ? (root.battery.state === UPowerDeviceState.Charging || root.battery.state === UPowerDeviceState.FullyCharged) : false
        activelyCharging: root.charging && root.battery && root.battery.changeRate > 0.5
        showPercent: Prefs.showBatteryPercent
        showIcon: Prefs.batteryShowIcon
        rTL: Prefs.barSegments ? segBattery.topLeftRadius : -1
        rTR: Prefs.barSegments ? segBattery.topRightRadius : -1
        rBL: Prefs.barSegments ? segBattery.bottomLeftRadius : -1
        rBR: Prefs.barSegments ? segBattery.bottomRightRadius : -1
      }
    }

    Segment {
      visible: Prefs.showDate && !BarPrefs.clockFaceHasDate
      clickable: Prefs.dashOnClick
      onClicked: DashboardState.toggle()
      Text {
        text: Qt.formatDateTime(clock.date, Prefs.dateFormat)
        font.family: Theme.fontBody
        font.pixelSize: 13 * Prefs.barFontScale
        font.weight: Prefs.barFontWeight
        color: Theme.m3onSurfaceVariant
      }
    }
}
