import QtQuick
import qs.theme

Item {
    id: root
    property var widget

    readonly property string hours: widget.hourStr
    readonly property string minutes: widget.minuteStr
    readonly property string seconds: widget.secondStr
    readonly property string ampm: widget.ampmStr
    readonly property bool hasMinutes: minutes !== ""
    readonly property bool hasSeconds: seconds !== ""

    readonly property string dayVal: widget.dayStr
    readonly property string monthVal: widget.monthStr.toUpperCase()
    readonly property string weekdayVal: widget.weekdayStr.toUpperCase()

    FontLoader {
        id: flex
        source: Qt.resolvedUrl("../../../assets/fonts/GoogleSansFlex.ttf")
    }
    readonly property bool installedFlex: Qt.fontFamilies().indexOf("Google Sans Flex") >= 0
    readonly property string face: flex.status === FontLoader.Ready && flex.name !== "" ? flex.name
        : (installedFlex ? "Google Sans Flex" : Theme.fontDisplay)
    readonly property var axes: ({ "wght": 700, "ROND": 100, "wdth": 100 })

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: root.widget.s(8)

        Item {
            id: clockBlock
            anchors.verticalCenter: parent.verticalCenter
            width: {
                const g2 = root.widget.s(2);
                if (root.hasSeconds) return hourText.width + root.widget.s(4) + stacked.width;
                if (root.hasMinutes) return minuteText.x + minuteText.width + (ampmText.visible ? ampmText.width + g2 : 0);
                return hourText.width + (ampmText.visible ? ampmText.width + g2 : 0);
            }
            height: {
                if (root.hasSeconds) return Math.max(hourText.height, stacked.height);
                if (root.hasMinutes) return minuteText.y + minuteText.height;
                return hourText.height;
            }

            Text {
                id: hourText
                x: 0
                anchors.verticalCenter: root.hasSeconds ? parent.verticalCenter : undefined
                y: 0
                text: root.hours
                font.family: root.face
                font.pixelSize: root.widget.s(root.hasSeconds ? 22 : 20)
                font.weight: Font.Bold
                font.variableAxes: root.axes
                font.letterSpacing: -0.8
                color: Theme.primary
            }

            Text {
                id: minuteText
                visible: !root.hasSeconds && root.hasMinutes
                x: hourText.width + root.widget.s(1)
                y: root.widget.s(7)
                text: root.minutes
                font.family: root.face
                font.pixelSize: root.widget.s(16)
                font.weight: Font.Bold
                font.variableAxes: root.axes
                font.letterSpacing: -0.5
                color: Theme.m3onSurface
            }

            Text {
                id: ampmText
                visible: !root.hasSeconds && root.ampm !== ""
                x: root.hasMinutes ? (minuteText.x + minuteText.width + root.widget.s(2)) : (hourText.width + root.widget.s(2))
                y: root.hasMinutes
                    ? (minuteText.y + minuteText.height - height - root.widget.s(1))
                    : (hourText.y + hourText.height - height - root.widget.s(1))
                text: root.ampm
                font.family: root.face
                font.pixelSize: root.widget.s(9)
                font.weight: Font.Bold
                font.variableAxes: root.axes
                color: Theme.m3onSurfaceVariant
            }

            Column {
                id: stacked
                visible: root.hasSeconds
                x: hourText.width + root.widget.s(4)
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                Row {
                    spacing: root.widget.s(2)
                    Text {
                        text: root.minutes
                        font.family: root.face
                        font.pixelSize: root.widget.s(12)
                        font.weight: Font.Bold
                        font.variableAxes: root.axes
                        font.letterSpacing: -0.4
                        color: Theme.m3onSurface
                    }
                    Text {
                        visible: root.ampm !== ""
                        text: root.ampm
                        font.family: root.face
                        font.pixelSize: root.widget.s(8)
                        font.weight: Font.Bold
                        font.variableAxes: root.axes
                        color: Theme.m3onSurfaceVariant
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: root.widget.s(1)
                    }
                }
                Text {
                    x: root.widget.s(2)
                    text: root.seconds
                    font.family: root.face
                    font.pixelSize: root.widget.s(10)
                    font.weight: Font.Bold
                    font.variableAxes: root.axes
                    font.letterSpacing: -0.3
                    color: Theme.tertiary
                }
            }
        }

        Rectangle {
            visible: root.widget.showDate
            width: root.widget.s(2)
            height: root.widget.s(16)
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: Qt.alpha(Theme.outlineVariant, 0.9)
        }

        Row {
            visible: root.widget.showDate
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.widget.s(3)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.dayVal
                font.family: root.face
                font.pixelSize: root.widget.s(15)
                font.weight: Font.Bold
                font.variableAxes: root.axes
                font.letterSpacing: -0.5
                color: Theme.tertiary
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                Text {
                    visible: root.weekdayVal !== ""
                    text: root.weekdayVal
                    font.family: root.face
                    font.pixelSize: root.widget.s(8)
                    font.weight: Font.Bold
                    font.variableAxes: root.axes
                    font.letterSpacing: 0.2
                    color: Theme.m3onSurfaceVariant
                }
                Text {
                    visible: root.monthVal !== ""
                    text: root.monthVal
                    font.family: root.face
                    font.pixelSize: root.widget.s(9)
                    font.weight: Font.Bold
                    font.variableAxes: root.axes
                    font.letterSpacing: -0.2
                    color: Theme.m3onSurface
                }
            }
        }
    }
}
