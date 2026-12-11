import QtQuick
import QtQuick.Layouts
import qs.components
import qs.theme
import "calendar_layout.js" as CalendarLayout

Item {
    id: root
    property int monthShift: 0
    readonly property var viewingDate: CalendarLayout.getDateInXMonthsTime(monthShift)
    readonly property var layout: CalendarLayout.getCalendarLayout(viewingDate, monthShift === 0)
    readonly property real cell: Math.max(18, Math.min(38, (width - 6 * 4) / 7, (height - 80) / 6.8))

    MouseArea {
        anchors.fill: parent
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0) root.monthShift--;
            else if (wheel.angleDelta.y < 0) root.monthShift++;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 6
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            PillButton {
                label: (root.monthShift !== 0 ? "• " : "") + root.viewingDate.toLocaleDateString(Qt.locale(), "MMMM yyyy")
                size: 36
                onClicked: root.monthShift = 0
            }
            Item { Layout.fillWidth: true }
            PillButton { icon: "chevron_left"; size: 36; onClicked: root.monthShift-- }
            PillButton { icon: "chevron_right"; size: 36; onClicked: root.monthShift++ }
        }

        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4
            Repeater {
                model: CalendarLayout.weekDays
                SText {
                    required property var modelData
                    width: root.cell
                    height: root.cell * 0.8
                    text: modelData.day
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurfaceVariant
                }
            }
        }

        Repeater {
            model: 6
            Row {
                id: weekRow
                required property int index
                Layout.alignment: Qt.AlignHCenter
                spacing: 4
                Repeater {
                    model: 7
                    Item {
                        id: dayCell
                        required property int index
                        readonly property var d: root.layout[weekRow.index][index]
                        width: root.cell
                        height: root.cell
                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.r(12)
                            color: dayCell.d.today === 1 ? Theme.primary : (dayMouse.containsMouse ? Theme.hover : "transparent")
                        }
                        SText {
                            anchors.centerIn: parent
                            text: dayCell.d.day
                            font.pixelSize: 13
                            font.weight: dayCell.d.today === 1 ? Font.Bold : Font.Normal
                            color: dayCell.d.today === 1 ? Theme.m3onPrimary
                                : dayCell.d.today === 0 ? Theme.m3onSurface : Qt.alpha(Theme.m3onSurfaceVariant, 0.5)
                        }
                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
}
