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
        readonly property bool open: SidebarState.open && focusedHere

        visible: open || panel.x < width - 1
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: 0
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "phoenix-sidebar"
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onOpenChanged: {
            if (open) Qt.callLater(() => keys.forceActiveFocus());
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: win.open
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    if (SidebarState.dialog !== "") SidebarState.closeDialog();
                    else SidebarState.hide();
                    event.accepted = true;
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: SidebarState.hide()
            }

            Item {
                id: panel
                readonly property int margin: 10
                readonly property real avail: parent.height - margin * 2
                readonly property real baseHeight: Math.min(avail, Math.max(600, Math.round(parent.height * 0.8)))
                readonly property real extra: content.item ? content.item.extraHeight : 0
                width: Math.min(460, parent.width - margin * 2)
                y: margin
                height: Math.min(avail, baseHeight + extra)
                x: win.open ? parent.width - width - margin : parent.width + 24

                Behavior on x {
                    SpringAnimation { spring: Theme.springStiffness; damping: Theme.springDamping; epsilon: 0.25 }
                }

                MouseArea { anchors.fill: parent }

                Loader {
                    id: content
                    anchors.fill: parent
                    active: win.visible
                    sourceComponent: SidebarContent { maxHeight: panel.avail }
                }
            }
        }
    }
}
