import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services
import qs.theme

HoverBody {
    id: popup

    readonly property var bat: {
        const list = UPower.devices.values;
        for (let i = 0; i < list.length; i++)
            if (list[i].isLaptopBattery) return list[i];
        return UPower.displayDevice;
    }
    readonly property real pct: bat ? Math.round(bat.percentage * 100) : 0
    readonly property int devState: bat ? bat.state : 0
    readonly property bool charging: devState === UPowerDeviceState.Charging
    readonly property bool full: devState === UPowerDeviceState.FullyCharged
    readonly property bool discharging: devState === UPowerDeviceState.Discharging

    readonly property string devName: bat ? (bat.model !== "" ? bat.model : (bat.nativePath !== "" ? bat.nativePath : "Battery")) : "Battery"
    readonly property string stateText: charging ? "Charging" : full ? "Fully charged" : discharging ? "On battery"
        : devState === UPowerDeviceState.Empty ? "Empty" : "Plugged in, not charging"

    readonly property real secs: bat ? (charging ? bat.timeToFull : discharging ? bat.timeToEmpty : 0) : 0
    function fmtTime(sec: real): string {
        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        if (h > 0) return h + " h " + (m < 10 ? "0" : "") + m + " min";
        return Math.max(1, m) + " min";
    }
    readonly property string timeBig: charging ? (secs > 0 ? fmtTime(secs) : "Charging")
        : full ? "Full"
        : discharging ? (secs > 0 ? fmtTime(secs) : "Estimating…")
        : "Plugged in"
    readonly property string timeSmall: charging ? (secs > 0 ? "until full" : "time left is being estimated")
        : full ? "no charge needed"
        : discharging ? (secs > 0 ? "until drained" : "time left is being estimated")
        : "not charging right now"

    readonly property bool hasHealth: bat ? bat.healthSupported : false
    readonly property real health: bat ? Math.max(0, Math.min(100, bat.healthPercentage)) : 0
    readonly property string healthText: health >= 85 ? "Excellent" : health >= 70 ? "Good" : health >= 50 ? "Fair" : "Worn"

    function batteryIcon(): string {
        if (charging) return "battery_charging_full";
        if (pct > 85) return "battery_full";
        if (pct > 55) return "battery_5_bar";
        if (pct > 30) return "battery_3_bar";
        if (pct > 12) return "battery_1_bar";
        return "battery_alert";
    }

    readonly property string timeLine: charging ? (secs > 0 ? fmtTime(secs) + " to full" : "Charging")
        : full ? "Fully charged"
        : discharging ? (secs > 0 ? fmtTime(secs) + " left" : "Estimating…")
        : "Plugged in"

    readonly property color fillColor: charging ? Qt.alpha(Theme.primary, 0.55)
        : (pct <= 15 && !full ? Qt.alpha(Theme.error, 0.5) : Qt.alpha(Theme.primary, 0.32))

    readonly property color fillHi: charging ? Qt.alpha(Theme.primary, 0.75)
        : (pct <= 15 && !full ? Qt.alpha(Theme.error, 0.7) : Qt.alpha(Theme.primary, 0.5))

    property real animFill: Math.max(0, Math.min(1, pct / 100))
    Behavior on animFill { NumberAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
    property real wavePhase: 0
    NumberAnimation on wavePhase {
        running: popup.active || popup.opacity > 0.01
        from: 0
        to: Math.PI * 2
        duration: popup.charging ? 1600 : 2600
        loops: Animation.Infinite
    }

    readonly property int capH: 88
    wantWidth: 380
    cardHeight: capH + gap

    Rectangle {
        visible: !popup.notch
        anchors.fill: parent
        radius: Theme.r(26)
        color: popup.cardFill
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.8)
    }

    readonly property real inFlare: popup.flare > 0 ? popup.flare : 14
    readonly property real gap: 2
    readonly property real inMargin: gap - inFlare
    Item {
        id: capsule
        x: popup.inMargin
        y: 0
        width: popup.cardWidth - popup.inMargin * 2
        height: popup.capH

        EdgeNotch {
            id: innerNotch
            bodyW: capsule.width - 2 * popup.inFlare
            bodyH: capsule.height
            radius: Math.max(0, Theme.r(26) - popup.gap)
            flare: popup.inFlare
            fillColor: Theme.surfaceContainerHighest
        }

        Item {
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: innerMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
            WaveFill {
                anchors.fill: parent
                fillLevel: popup.animFill
                waveAmp: Math.min(popup.charging ? 7 : 5, parent.width * popup.animFill, parent.width * (1 - popup.animFill))
                phase: popup.wavePhase
                color1: popup.fillHi
                color2: popup.fillColor
            }
        }
        EdgeNotch {
            id: innerMask
            visible: false
            bodyW: innerNotch.bodyW
            bodyH: innerNotch.bodyH
            radius: innerNotch.radius
            flare: innerNotch.flare
            fillColor: "black"
        }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: popup.inFlare + 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            Text {
                text: popup.pct + "%"
                font.family: Theme.fontDisplay
                font.pixelSize: 34
                font.weight: Font.Bold
                color: Theme.m3onSurface
            }
            Text {
                text: popup.timeLine
                font.family: Theme.fontBody
                font.pixelSize: 13
                color: Theme.m3onSurface
                opacity: 0.85
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: popup.inFlare + 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            component ProfileButton: Rectangle {
                id: pb
                property string icon: ""
                property int profile: PowerProfile.Balanced
                readonly property bool active: PowerProfiles.profile === profile
                width: 56
                height: 56
                radius: pbMouse.pressed ? Theme.r(14) : (active ? Theme.pill(height) : Theme.r(18))
                color: active ? Theme.primaryContainer : (pbMouse.containsMouse ? Qt.alpha(Theme.m3onSurface, 0.14) : Qt.alpha(Theme.m3onSurface, 0.07))

                Behavior on radius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
                Behavior on color { ColorAnimation { duration: Theme.durFast } }

                MaterialIcon {
                    anchors.centerIn: parent
                    text: pb.icon
                    size: 28
                    fill: pb.active ? 1 : 0
                    color: pb.active ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                }
                MouseArea {
                    id: pbMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: PowerProfiles.profile = pb.profile
                }
            }

            ProfileButton { icon: "energy_savings_leaf"; profile: PowerProfile.PowerSaver }
            ProfileButton { icon: "airwave"; profile: PowerProfile.Balanced }
            ProfileButton {
                visible: PowerProfiles.hasPerformanceProfile
                icon: "local_fire_department"
                profile: PowerProfile.Performance
            }
        }
    }
}
