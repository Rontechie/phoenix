import QtQuick
import Quickshell
import qs.components
import qs.theme

Tile {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property date now: clock.date
    readonly property int year: now.getFullYear()
    readonly property int month: now.getMonth()
    readonly property int firstOffset: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property int daysInMonth: new Date(year, month + 1, 0).getDate()
    readonly property int cell: 32

    implicitWidth: cell * 7 + Theme.pad * 2
    implicitHeight: col.implicitHeight + Theme.pad * 2

    Column {
        id: col
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: Qt.formatDate(root.now, "MMMM yyyy")
            font.family: Theme.fontDisplay
            font.pixelSize: 18
            font.weight: Font.Bold
            color: Theme.m3onSurface
        }

        Grid {
            columns: 7

            Repeater {
                model: ["M", "T", "W", "T", "F", "S", "S"]
                Text {
                    required property string modelData
                    width: root.cell
                    height: root.cell
                    text: modelData
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
            }

            Repeater {
                model: 42
                Item {
                    id: dayCell
                    required property int index
                    readonly property int day: index - root.firstOffset + 1
                    readonly property bool valid: day >= 1 && day <= root.daysInMonth
                    readonly property bool today: valid && day === root.now.getDate()

                    width: root.cell
                    height: root.cell

                    Rectangle {
                        anchors.centerIn: parent
                        width: root.cell - 4
                        height: width
                        radius: Theme.pill(width)
                        visible: dayCell.today
                        color: Theme.primary
                    }
                    Text {
                        anchors.centerIn: parent
                        text: dayCell.valid ? dayCell.day : ""
                        font.family: Theme.fontBody
                        font.pixelSize: 13
                        font.weight: dayCell.today ? Font.Bold : Font.Normal
                        color: dayCell.today ? Theme.m3onPrimary : Theme.m3onSurface
                    }
                }
            }
        }
    }
}
