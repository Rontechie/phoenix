import QtQuick
import Quickshell.Hyprland
import qs.config
import qs.theme

Row {
    spacing: 6

    Repeater {
        model: Config.workspaceCount

        Rectangle {
            id: dot
            required property int index
            readonly property int wsId: index + 1
            readonly property bool active: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id === wsId : false
            readonly property bool occupied: Array.from(Hyprland.workspaces.values).some(w => w.id === wsId)

            height: 20
            width: active ? 44 : 20
            radius: height / 2
            color: active ? Theme.primary : (occupied ? Qt.alpha(Theme.m3onSurfaceVariant, 0.55) : Qt.alpha(Theme.m3onSurfaceVariant, 0.22))

            Behavior on width {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
            Behavior on color {
                ColorAnimation { duration: Theme.durFast }
            }

            Text {
                anchors.centerIn: parent
                visible: dot.active
                text: dot.wsId
                font.family: Theme.fontDisplay
                font.pixelSize: 12
                font.weight: Font.Bold
                color: Theme.m3onPrimary
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("workspace " + dot.wsId)
            }
        }
    }
}
