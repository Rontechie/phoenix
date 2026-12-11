import QtQuick
import qs.config
import qs.services
import qs.theme

DashCard {
    id: root
    tinted: true
    pad: 16

    property real pop: 1
    Behavior on pop { SpringAnimation { spring: 5; damping: 0.18; epsilon: 0.001 } }
    Connections {
        target: ClockInfo
        function onMinutesChanged() { root.pop = 1.14; Qt.callLater(() => root.pop = 1); }
    }

    readonly property bool analog: Prefs.dashClockAnalog
    readonly property bool showDate: Prefs.dashClockDate

    Item {
        anchors.fill: parent
        anchors.margins: root.pad
        visible: !root.analog

        Row {
            id: timeRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Text {
                id: timeText
                anchors.verticalCenter: parent.verticalCenter
                scale: root.pop
                transformOrigin: Item.Left
                text: ClockInfo.hours + ":" + ClockInfo.minutes
                font.family: Theme.fontDisplay
                font.pixelSize: Math.min(root.height * 0.55, 64)
                font.weight: Font.Bold
                color: root.contentColor
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                visible: ClockInfo.seconds !== "" || ClockInfo.ampm !== ""
                Text {
                    visible: ClockInfo.seconds !== ""
                    text: ClockInfo.seconds
                    font.family: Theme.fontBody
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    color: root.mutedColor
                }
                Text {
                    visible: ClockInfo.ampm !== ""
                    text: ClockInfo.ampm
                    font.family: Theme.fontBody
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    color: root.mutedColor
                }
            }
        }
        Text {
            visible: root.showDate
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: ClockInfo.weekdayShort + "\n" + ClockInfo.day + " " + ClockInfo.monthShort
            horizontalAlignment: Text.AlignRight
            font.family: Theme.fontBody
            font.pixelSize: 16
            font.weight: Font.Medium
            lineHeight: 1.1
            color: root.mutedColor
        }
    }

    Item {
        anchors.fill: parent
        anchors.margins: root.pad
        visible: root.analog

        Rectangle {
            id: dial
            readonly property real hrs: Number(Qt.formatDateTime(ClockInfo.now, "h")) % 12
            readonly property real mins: Number(ClockInfo.minutes)
            readonly property real secs: ClockInfo.seconds !== "" ? Number(ClockInfo.seconds) : 0

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            width: Math.min(parent.height, parent.width)
            height: width
            radius: width / 2
            color: root.chipColor

            Repeater {
                model: 12
                Rectangle {
                    required property int index
                    width: index % 3 === 0 ? 3 : 2
                    height: index % 3 === 0 ? 7 : 4
                    radius: width / 2
                    color: Qt.alpha(root.contentColor, index % 3 === 0 ? 0.9 : 0.45)
                    x: dial.width / 2 - width / 2
                    y: 4
                    transform: Rotation {
                        origin.x: width / 2
                        origin.y: dial.height / 2 - 4
                        angle: index * 30
                    }
                }
            }
            Rectangle {
                width: 4; height: dial.height * 0.26; radius: 2
                color: root.contentColor
                x: dial.width / 2 - width / 2
                y: dial.height / 2 - height
                transform: Rotation { origin.x: 2; origin.y: dial.height * 0.26; angle: (dial.hrs + dial.mins / 60) * 30 }
            }
            Rectangle {
                width: 3; height: dial.height * 0.38; radius: 1.5
                color: root.contentColor
                x: dial.width / 2 - width / 2
                y: dial.height / 2 - height
                transform: Rotation { origin.x: 1.5; origin.y: dial.height * 0.38; angle: (dial.mins + dial.secs / 60) * 6 }
            }
            Rectangle {
                visible: ClockInfo.seconds !== ""
                width: 1.5; height: dial.height * 0.4; radius: 1
                color: Theme.tertiary
                x: dial.width / 2 - width / 2
                y: dial.height / 2 - height
                transform: Rotation { origin.x: 0.75; origin.y: dial.height * 0.4; angle: dial.secs * 6 }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 8; height: 8; radius: 4
                color: root.contentColor
            }
        }
        Text {
            visible: root.showDate
            anchors.left: dial.right
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: ClockInfo.fullDate
            font.family: Theme.fontBody
            font.pixelSize: 17
            font.weight: Font.Medium
            color: root.contentColor
        }
    }
}
