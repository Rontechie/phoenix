import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme

HoverBody {
    id: popup

    function formatBytes(b: real): string {
        return (b / 1073741824).toFixed(1) + " GB";
    }

    wantWidth: Math.max(240, Math.ceil(row.implicitWidth) + 32)
    cardHeight: Math.ceil(row.implicitHeight) + 32

    onOpened: StatsDetail.watching++
    onClosed: StatsDetail.watching--
    Component.onDestruction: if (active) StatsDetail.watching--

    Rectangle {
        visible: !popup.notch
        anchors.fill: parent
        radius: Theme.r(26)
        color: popup.cardFill
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.8)
    }

    component HeaderRow: RowLayout {
        property string icon: ""
        property string label: ""
        spacing: 8
        MaterialIcon {
            text: parent.icon
            size: 22
            fill: 1
            color: Theme.primary
        }
        Text {
            text: parent.label
            font.family: Theme.fontDisplay
            font.pixelSize: 16
            font.weight: Font.DemiBold
            color: Theme.m3onSurface
        }
    }

    component ValueRow: RowLayout {
        property string icon: ""
        property string label: ""
        property string value: ""
        Layout.fillWidth: true
        spacing: 8
        MaterialIcon {
            text: parent.icon
            size: 18
            fill: 1
            color: Theme.m3onSurfaceVariant
        }
        Text {
            text: parent.label
            font.family: Theme.fontBody
            font.pixelSize: 13
            color: Theme.m3onSurfaceVariant
        }
        Item { Layout.fillWidth: true; Layout.minimumWidth: 8 }
        Text {
            text: parent.value
            font.family: Theme.fontBody
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Theme.m3onSurface
        }
    }

    RowLayout {
        id: row
        x: 16
        y: 16
        width: popup.cardWidth - 32
        spacing: 22

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: 8

            HeaderRow { icon: "memory"; label: "RAM" }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                ValueRow { icon: "clock_loader_60"; label: "Used:"; value: popup.formatBytes(StatsDetail.memUsed) }
                ValueRow { icon: "check_circle"; label: "Free:"; value: popup.formatBytes(StatsDetail.memFree) }
                ValueRow { icon: "empty_dashboard"; label: "Total:"; value: popup.formatBytes(StatsDetail.memTotal) }
            }
        }

        ColumnLayout {
            visible: StatsDetail.swapTotal > 0
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: 8

            HeaderRow { icon: "swap_horiz"; label: "Swap" }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                ValueRow { icon: "clock_loader_60"; label: "Used:"; value: popup.formatBytes(StatsDetail.swapUsed) }
                ValueRow { icon: "check_circle"; label: "Free:"; value: popup.formatBytes(StatsDetail.swapFree) }
                ValueRow { icon: "empty_dashboard"; label: "Total:"; value: popup.formatBytes(StatsDetail.swapTotal) }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: 8

            HeaderRow { icon: "planner_review"; label: "CPU" }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                ValueRow { icon: "bolt"; label: "Load:"; value: Math.round(SystemStats.cpu) + "%" }
            }
        }
    }
}
