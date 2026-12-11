import QtQuick
import qs.theme

DashCard {
    id: root
    property string icon: ""
    property string label: ""
    property string sub: ""
    property real value: 0
    property var history: []
    property bool lowIsBad: false
    property real warn: 75
    property real critical: 90

    readonly property bool isCritical: lowIsBad ? value < critical : value > critical
    readonly property bool isWarn: lowIsBad ? value < warn : value > warn
    readonly property color levelColor: isCritical ? Theme.error : (isWarn ? Theme.tertiary : Theme.primary)

    Sparkline {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: parent.height * 0.45
        visible: root.history.length > 1
        samples: root.history
        lineColor: root.levelColor
    }

    Row {
        anchors.centerIn: parent
        spacing: 10

        RingGauge {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(56, root.height - 24)
            height: width
            value: root.value
            icon: root.icon
            color: root.levelColor
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            Text {
                text: Math.round(root.value) + "%"
                font.family: Theme.fontDisplay
                font.pixelSize: 22
                font.weight: Font.Bold
                color: root.contentColor
            }
            Text {
                text: root.label
                font.family: Theme.fontBody
                font.pixelSize: 11
                color: root.mutedColor
            }
            Text {
                visible: root.sub !== ""
                text: root.sub
                font.family: Theme.fontBody
                font.pixelSize: 10
                color: root.mutedColor
            }
        }
    }
}
