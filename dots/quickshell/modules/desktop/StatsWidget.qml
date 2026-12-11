import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

RowLayout {
    spacing: Theme.gap

    component Stat: Tile {
        id: stat
        property string icon
        property string label
        property real value: 0

        implicitWidth: 104
        implicitHeight: 112

        MaterialIcon {
            x: 14
            y: 12
            text: stat.icon
            size: 22
            fill: 1
            color: Theme.primary
        }
        Text {
            x: 42
            y: 14
            text: stat.label
            font.family: Theme.fontBody
            font.pixelSize: 12
            color: Theme.m3onSurfaceVariant
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.bottom: track.top
            anchors.bottomMargin: 8
            text: Math.round(stat.value) + "%"
            font.family: Theme.fontDisplay
            font.pixelSize: 30
            font.weight: Font.Bold
            color: Theme.m3onSurface
        }
        Rectangle {
            id: track
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 14
            height: 8
            radius: Theme.r(4)
            color: Theme.surfaceContainerHighest

            Rectangle {
                height: parent.height
                radius: Theme.r(4)
                width: parent.width * Math.max(0, Math.min(100, stat.value)) / 100
                color: Theme.primary
                Behavior on width {
                    NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects }
                }
            }
        }
    }

    Stat { icon: "speed"; label: "CPU"; value: SystemStats.cpu }
    Stat { icon: "memory"; label: "RAM"; value: SystemStats.mem }
    Stat { icon: "hard_drive"; label: "Disk"; value: SystemStats.disk }
}
