pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.components
import qs.config
import qs.services
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property bool focusedHere: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name === modelData.name : true
        readonly property bool open: PolkitService.active && focusedHere

        visible: open || dialog.height > 0.5 || scrim.opacity > 0.01
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "phoenix-polkit"
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        function focusInput(): void {
            input.text = "";
            input.forceActiveFocus();
        }
        onOpenChanged: if (open) Qt.callLater(focusInput)

        Connections {
            target: PolkitService
            function onReadyChanged() {
                if (PolkitService.ready && win.open) win.focusInput();
            }
        }

        readonly property list<real> decel: [0.05, 0.7, 0.1, 1, 1, 1]
        readonly property list<real> accel: [0.3, 0, 0.8, 0.15, 1, 1]

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: PolkitService.cancel()

            Rectangle {
                id: scrim
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.5)
                opacity: win.open && Prefs.polkitDim ? 1 : 0
                Behavior on opacity {
                    NumberAnimation { duration: 200 }
                }
            }
            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                id: dialog
                readonly property real fullH: content.implicitHeight + radius * 2
                readonly property real targetY: parent.height / 2 - fullH / 2

                width: 450
                height: win.open ? fullH : 0
                y: win.open ? targetY : targetY - 60
                anchors.horizontalCenter: parent.horizontalCenter
                radius: Theme.r(23)
                color: Theme.surfaceContainerHigh
                clip: true

                Behavior on height {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: win.open ? win.decel : win.accel
                    }
                }
                Behavior on y {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: win.open ? win.decel : win.accel
                    }
                }

                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    id: content
                    x: dialog.radius
                    y: dialog.radius
                    width: dialog.width - dialog.radius * 2
                    spacing: 16
                    opacity: win.open ? 1 : 0
                    Behavior on opacity {
                        NumberAnimation { duration: 200 }
                    }

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: "security"
                        size: 26
                        color: Theme.m3onSecondaryContainer
                    }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        text: "Authentication"
                        font.family: Theme.fontDisplay
                        font.pixelSize: 22
                        color: Theme.m3onSurface
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.Wrap
                        text: PolkitService.message
                        font.family: Theme.fontBody
                        font.pixelSize: 14
                        color: Theme.m3onSurfaceVariant
                    }

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: 56

                        Rectangle {
                            anchors.fill: parent
                            radius: 6
                            color: "transparent"
                            border.width: input.activeFocus || PolkitService.failCount > 0 ? 2 : 1
                            border.color: PolkitService.failCount > 0 ? Theme.error
                                : input.activeFocus ? Theme.primary : Qt.alpha(Theme.m3onSurfaceVariant, 0.6)
                            Behavior on border.color {
                                ColorAnimation { duration: 150 }
                            }
                        }
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text === ""
                            text: PolkitService.prompt
                            font.family: Theme.fontBody
                            font.pixelSize: 15
                            color: Qt.alpha(Theme.m3onSurfaceVariant, 0.7)
                        }
                        TextInput {
                            id: input
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            enabled: PolkitService.ready
                            selectByMouse: true
                            echoMode: PolkitService.hidden ? TextInput.Password : TextInput.Normal
                            font.family: Theme.fontBody
                            font.pixelSize: 15
                            color: Theme.m3onSurface
                            selectionColor: Theme.secondaryContainer
                            selectedTextColor: Theme.m3onSecondaryContainer
                            onAccepted: PolkitService.submit(text)
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: -6
                        visible: text !== ""
                        wrapMode: Text.Wrap
                        text: PolkitService.hint !== "" ? PolkitService.hint
                            : (PolkitService.failCount > 0 && PolkitService.ready ? "That did not work. Try again." : "")
                        font.family: Theme.fontBody
                        font.pixelSize: 13
                        color: PolkitService.hintIsError || PolkitService.failCount > 0 ? Theme.error : Theme.m3onSurfaceVariant
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Item {
                            Layout.fillWidth: true
                        }

                        component DialogButton: Item {
                            id: btn
                            property string text: ""
                            property bool enabled2: true
                            signal clicked()
                            implicitHeight: 36
                            implicitWidth: label.implicitWidth + 28

                            Rectangle {
                                anchors.fill: parent
                                radius: height / 2
                                color: btn.enabled2 && btnMouse.containsMouse ? Qt.alpha(Theme.primary, 0.12) : "transparent"
                                Behavior on color {
                                    ColorAnimation { duration: 150 }
                                }
                            }
                            Text {
                                id: label
                                anchors.centerIn: parent
                                text: btn.text
                                font.family: Theme.fontBody
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: btn.enabled2 ? Theme.primary : Qt.alpha(Theme.m3onSurface, 0.38)
                            }
                            MouseArea {
                                id: btnMouse
                                anchors.fill: parent
                                enabled: btn.enabled2
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: btn.clicked()
                            }
                        }

                        DialogButton {
                            text: "Cancel"
                            onClicked: PolkitService.cancel()
                        }
                        DialogButton {
                            text: "OK"
                            enabled2: PolkitService.ready
                            onClicked: PolkitService.submit(input.text)
                        }
                    }
                }
            }
        }
    }
}
