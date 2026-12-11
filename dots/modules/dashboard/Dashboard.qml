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
        readonly property bool open: DashboardState.open && focusedHere

        property bool up: false
        visible: up
        Timer {
            id: hideLater
            interval: 1100
            onTriggered: if (!win.open) win.up = false
        }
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
        WlrLayershell.namespace: "phoenix-dashboard"
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onOpenChanged: {
            if (open) {
                hideLater.stop();
                up = true;
                Qt.callLater(() => keys.forceActiveFocus());
            } else {
                hideLater.restart();
            }
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: win.open
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    DashboardState.hide();
                    event.accepted = true;
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: DashboardState.hide()
            }

            Item {
                id: panel

                readonly property real flare: 22
                readonly property real extra: 70

                readonly property real fullW: (content.item ? content.item.implicitWidth : 860) + flare * 2
                property real fullH: content.item ? content.item.implicitHeight : 400
                Behavior on fullH {
                    SpringAnimation { spring: Theme.springStiffness; damping: Theme.springDamping; epsilon: 0.25 }
                }

                width: Math.min(parent.width, fullW)
                height: Math.min(parent.height, fullH)
                x: (parent.width - width) / 2

                property real slide: win.open ? 0 : -(win.height + 40)
                Behavior on slide {
                    SpringAnimation { spring: 2.3; damping: 0.2; epsilon: 0.2 }
                }
                y: Math.min(slide, extra - 8)

                MouseArea { anchors.fill: parent }

                NotchShape {
                    x: 0
                    y: -panel.extra
                    width: panel.width
                    height: panel.height + panel.extra
                    extend: panel.extra
                    fillColor: Theme.surfaceContainerLow
                    flare: panel.flare
                    radius: Theme.radiusLg
                }

                Item {
                    x: panel.flare
                    width: panel.width - panel.flare * 2
                    height: panel.height
                    opacity: win.open ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 160 } }

                    Loader {
                        id: content
                        x: (parent.width - width) / 2
                        y: 0
                        active: win.up
                        sourceComponent: DashboardContent {}
                    }
                }
            }
        }
    }
}
