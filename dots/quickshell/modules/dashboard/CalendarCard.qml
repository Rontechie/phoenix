import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.theme
import "../sidebar/calendar_layout.js" as CalendarLayout

DashCard {
    id: root
    pad: 10
    hoverScale: 1.0

    property int monthShift: 0
    readonly property var viewingDate: CalendarLayout.getDateInXMonthsTime(monthShift)
    readonly property var layout: CalendarLayout.getCalendarLayout(viewingDate, monthShift === 0)
    readonly property real cellH: Math.max(18, (height - pad * 2 - 34 - 32) / 6.7)
    readonly property real cellW: Math.max(24, (width - pad * 2 - 6 * 4) / 7)
    readonly property real mark: Math.min(cellW, cellH)

    MouseArea {
        anchors.fill: parent
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0) root.monthShift--;
            else if (wheel.angleDelta.y < 0) root.monthShift++;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.pad
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 4
            PillButton {
                label: (root.monthShift !== 0 ? "• " : "") + root.viewingDate.toLocaleDateString(Qt.locale(), "MMMM yyyy")
                size: 34
                onClicked: root.monthShift = 0
            }
            Item { Layout.fillWidth: true }
            PillButton { icon: "chevron_left"; size: 34; onClicked: root.monthShift-- }
            PillButton { icon: "chevron_right"; size: 34; onClicked: root.monthShift++ }
        }

        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4
            Repeater {
                model: CalendarLayout.weekDays
                Text {
                    required property var modelData
                    required property int index
                    width: root.cellW
                    height: root.cellH * 0.7
                    text: modelData.day
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: Prefs.dashWeekends && index >= 5 ? Theme.tertiary : Theme.m3onSurfaceVariant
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
                        readonly property bool weekend: Prefs.dashWeekends && index >= 5
                        width: root.cellW
                        height: root.cellH
                        Rectangle {
                            anchors.centerIn: parent
                            width: root.mark
                            height: root.mark
                            radius: Theme.r(14)
                            color: dayCell.d.today === 1 ? Theme.primary : (dayMouse.containsMouse ? Theme.hover : "transparent")
                            scale: dayCell.d.today === 1 ? 1 : (dayMouse.containsMouse ? 1.06 : 1)
                            Behavior on scale { SpringAnimation { spring: Theme.springStiffness * 1.4; damping: Theme.springDamping; epsilon: 0.002 } }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: dayCell.d.day
                            font.family: Theme.fontBody
                            font.pixelSize: 13
                            font.weight: dayCell.d.today === 1 ? Font.Bold : Font.Normal
                            color: dayCell.d.today === 1 ? Theme.m3onPrimary
                                : dayCell.d.today === 0 ? (dayCell.weekend ? Theme.tertiary : Theme.m3onSurface)
                                : Qt.alpha(Theme.m3onSurfaceVariant, 0.5)
                        }
                        MouseArea { id: dayMouse; anchors.fill: parent; hoverEnabled: true }
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
}
