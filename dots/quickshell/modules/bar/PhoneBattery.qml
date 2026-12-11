import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.services
import qs.theme

RowLayout {
    id: root
    spacing: 9 * k

    readonly property real k: Prefs.barFontScale
    readonly property var battery: UPower.displayDevice
    readonly property real batteryPct: battery ? battery.percentage : 0
    readonly property bool hasBattery: Prefs.showBattery && (battery ? (battery.ready && battery.isLaptopBattery) : false)
    readonly property bool charging: battery ? (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged) : false

    readonly property bool saver: PowerProfiles.profile === PowerProfile.PowerSaver
    readonly property bool perf: PowerProfiles.profile === PowerProfile.Performance
    readonly property color saverColor: "#f9c846"

    Item {
        visible: root.hasBattery
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: pill.width + 3.5 * root.k
        implicitHeight: pill.height

        Rectangle {
            id: pill
            width: 38 * root.k
            height: 21 * root.k
            radius: 7 * root.k
            color: Qt.alpha(Theme.m3onSurface, 0.3)
            clip: true

            readonly property real level: Math.max(0, Math.min(1, root.batteryPct))
            readonly property color fillColor: root.charging ? "#86d99b"
                : root.saver ? root.saverColor
                : (level <= 0.15 ? Theme.error : Theme.m3onSurface)

            Rectangle {
                id: fillRect
                height: parent.height
                width: Math.max(parent.height * 0.5, parent.width * pill.level)
                radius: pill.radius
                color: pill.fillColor
                Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutQuint } }
            }

            Text {
                anchors.centerIn: parent
                text: Math.round(pill.level * 100)
                font.family: Theme.fontBody
                font.pixelSize: 14.5 * root.k
                font.weight: Font.Black
                color: Theme.m3onSurface
            }
            Item {
                width: fillRect.width
                height: parent.height
                clip: true
                Text {
                    x: (pill.width - width) / 2
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(pill.level * 100)
                    font.family: Theme.fontBody
                    font.pixelSize: 14.5 * root.k
                    font.weight: Font.Black
                    color: Qt.rgba(0, 0, 0, 0.85)
                }
            }
        }

        Rectangle {
            anchors.left: pill.right
            anchors.leftMargin: 1.2 * root.k
            anchors.verticalCenter: pill.verticalCenter
            width: 2.3 * root.k
            height: 7 * root.k
            radius: width / 2
            color: Qt.alpha(Theme.m3onSurface, 0.4)
        }
    }

    MaterialIcon {
        visible: root.saver || root.perf
        Layout.alignment: Qt.AlignVCenter
        Layout.leftMargin: root.hasBattery ? -13 * root.k : 0
        text: root.saver ? "add" : "rocket_launch"
        size: (root.saver ? 20 : 19) * root.k
        fill: 1
        color: root.saver ? root.saverColor : Theme.m3onSurface
    }
}
