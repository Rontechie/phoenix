import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme

HoverBody {
    id: popup

    readonly property real warnAt: 85

    wantWidth: 340
    cardHeight: body.implicitHeight + 32

    onOpened: {
        StatsDetail.watching++;
        SysInfo.load();
    }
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

    component Stat: ColumnLayout {
        id: st
        property string icon: ""
        property string label: ""
        property real value: 0
        property string detail: ""
        readonly property bool hot: value >= popup.warnAt
        Layout.fillWidth: true
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            MaterialIcon {
                text: st.icon
                size: 20
                fill: 1
                color: st.hot ? Theme.error : Theme.primary
            }
            Text {
                text: st.label
                font.family: Theme.fontBody
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.m3onSurface
            }
            Item { Layout.fillWidth: true }
            Text {
                text: Math.round(st.value) + "%"
                font.family: Theme.fontDisplay
                font.pixelSize: 18
                font.weight: Font.Bold
                color: st.hot ? Theme.error : Theme.m3onSurface
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 8
            radius: 4
            color: Theme.surfaceContainerHighest
            Rectangle {
                width: Math.max(parent.height, parent.width * Math.max(0, Math.min(100, st.value)) / 100)
                height: parent.height
                radius: 4
                color: st.hot ? Theme.error : Theme.primary
                Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
            }
        }
        Text {
            visible: text !== ""
            Layout.fillWidth: true
            text: st.detail
            elide: Text.ElideRight
            font.family: Theme.fontBody
            font.pixelSize: 12
            color: Theme.m3onSurfaceVariant
        }
    }

    ColumnLayout {
        id: body
        x: 16
        y: 16
        width: popup.cardWidth - 32
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            spacing: 12
            Rectangle {
                Layout.preferredWidth: 46
                Layout.preferredHeight: 46
                radius: width / 2
                color: Theme.primaryContainer
                MaterialIcon {
                    anchors.centerIn: parent
                    text: "monitor_heart"
                    size: 26
                    fill: 1
                    color: Theme.m3onPrimaryContainer
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Text {
                    Layout.fillWidth: true
                    text: "System"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurface
                }
                Text {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: SysInfo.cpu
                    elide: Text.ElideRight
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
            }
        }

        Stat {
            visible: Prefs.statsCpu
            icon: "memory"
            label: "CPU"
            value: SystemStats.cpu
            detail: {
                const parts = [];
                if (StatsDetail.load !== "") parts.push("Load " + StatsDetail.load);
                if (StatsDetail.tempC > 0) parts.push(Math.round(StatsDetail.tempC) + "°C");
                return parts.join("  ·  ");
            }
        }

        ColumnLayout {
            visible: Prefs.statsMem
            Layout.fillWidth: true
            spacing: 6

            Stat {
                icon: "developer_board"
                label: "Memory"
                value: SystemStats.mem
                detail: StatsDetail.memTotal > 0
                    ? StatsDetail.fmt(StatsDetail.memUsed) + " of " + StatsDetail.fmt(StatsDetail.memTotal) + " used"
                        + (StatsDetail.swapTotal > 0 ? "  ·  swap " + StatsDetail.fmt(StatsDetail.swapUsed) + " of " + StatsDetail.fmt(StatsDetail.swapTotal) : "")
                    : ""
            }
            Repeater {
                model: StatsDetail.topMem
                RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.leftMargin: 28
                    spacing: 8
                    Text {
                        Layout.fillWidth: true
                        text: modelData.name
                        elide: Text.ElideRight
                        font.family: Theme.fontBody
                        font.pixelSize: 12
                        color: Theme.m3onSurfaceVariant
                    }
                    Text {
                        text: StatsDetail.fmt(modelData.bytes)
                        font.family: Theme.fontBody
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: Theme.m3onSurface
                    }
                }
            }
        }

        Stat {
            visible: Prefs.statsDisk
            icon: "hard_drive"
            label: "Disk"
            value: SystemStats.disk
            detail: StatsDetail.diskSize > 0
                ? StatsDetail.fmt(StatsDetail.diskUsed) + " of " + StatsDetail.fmt(StatsDetail.diskSize) + " used  ·  " + StatsDetail.fmt(StatsDetail.diskFree) + " free"
                : ""
        }
    }
}
