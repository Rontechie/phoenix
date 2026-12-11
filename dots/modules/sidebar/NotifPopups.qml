pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property bool focusedHere: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name === modelData.name : true

        visible: focusedHere && Notifs.popups.length > 0
        anchors {
            top: true
            right: true
        }
        margins {
            top: 12
            right: 12
        }
        implicitWidth: 380
        implicitHeight: Math.max(1, stack.implicitHeight)
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "phoenix-notifications"

        Column {
            id: stack
            width: parent.width
            spacing: 8

            Repeater {
                model: Notifs.popups.slice(0, 4)
                NotifCard {
                    required property var modelData
                    item: modelData
                    popup: true
                    width: stack.width
                }
            }
        }
    }
}
