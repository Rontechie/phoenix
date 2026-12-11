import QtQuick
import QtQuick.Layouts
import qs.services
import qs.theme

Item {
    id: root

    property bool wide: false
    readonly property color hourColor: Theme.m3onSurface
    readonly property color minuteColor: Theme.primary
    readonly property color dateColor: Theme.m3onSurfaceVariant

    component ShadowText: Text {
        font.family: Theme.fontDisplay
        font.weight: Font.Bold
        Text {
            anchors.fill: parent
            anchors.topMargin: 3
            anchors.bottomMargin: -3
            font.family: parent.font.family
            font.pixelSize: parent.font.pixelSize
            font.weight: parent.font.weight
            font.letterSpacing: parent.font.letterSpacing
            color: Qt.rgba(0, 0, 0, 0.32)
            text: parent.text
            z: -1
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        visible: !root.wide
        spacing: 8
        scale: Math.min(root.width / Math.max(1, implicitWidth), root.height / Math.max(1, implicitHeight))

        ShadowText {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: -28
            text: WidgetClock.hours
            color: root.hourColor
            font.pixelSize: 150
        }
        ShadowText {
            Layout.alignment: Qt.AlignHCenter
            text: WidgetClock.minutes
            color: root.minuteColor
            font.pixelSize: 150
        }
        ShadowText {
            Layout.alignment: Qt.AlignHCenter
            text: WidgetClock.dateLine
            color: root.dateColor
            font.pixelSize: 16
            font.weight: Font.Medium
            font.letterSpacing: 1.4
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        visible: root.wide
        spacing: 8
        scale: Math.min(root.width / Math.max(1, implicitWidth), root.height / Math.max(1, implicitHeight))

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4
            ShadowText {
                text: WidgetClock.hours
                color: root.hourColor
                font.pixelSize: 120
            }
            ShadowText {
                Layout.alignment: Qt.AlignVCenter
                text: ":"
                color: root.dateColor
                font.pixelSize: 80
            }
            ShadowText {
                text: WidgetClock.minutes
                color: root.minuteColor
                font.pixelSize: 120
            }
            ShadowText {
                visible: text !== ""
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 24
                text: WidgetClock.ampm
                color: root.dateColor
                font.pixelSize: 28
            }
        }
        ShadowText {
            Layout.alignment: Qt.AlignHCenter
            text: WidgetClock.dateLine
            color: root.dateColor
            font.pixelSize: 16
            font.weight: Font.Medium
            font.letterSpacing: 1.4
        }
    }
}
