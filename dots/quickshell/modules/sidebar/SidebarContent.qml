pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.modules.settings
import qs.services
import qs.theme

Rectangle {
    id: root
    radius: Theme.radiusLg
    color: Theme.surfaceContainerLow
    border.width: 1
    border.color: Qt.alpha(Theme.outlineVariant, 0.5)

    property real maxHeight: height
    readonly property real notifMin: 120
    readonly property real fixedHeight: 20 + header.implicitHeight + sliders.implicitHeight + toggles.implicitHeight + 40
    readonly property bool tight: maxHeight - fixedHeight - notifMin < 230
    readonly property real extraHeight: SidebarState.editToggles ? 0 : Math.max(0, bottom.implicitHeight - 56)

    Component.onCompleted: {
        Net.watching++;
        Net.refresh();
        SysInfo.load();
        Brightness.refresh();
        Night.fetchState();
    }
    Component.onDestruction: Net.watching--

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        RowLayout {
            id: header
            Layout.fillWidth: true
            Layout.topMargin: 2
            spacing: 8

            Rectangle {
                implicitHeight: 40
                implicitWidth: upRow.implicitWidth + 28
                radius: Theme.pill(height)
                color: Theme.surfaceContainerHighest
                Row {
                    id: upRow
                    anchors.centerIn: parent
                    spacing: 8
                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "timer"
                        size: 20
                        color: Theme.m3onSurfaceVariant
                    }
                    SText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: SysInfo.uptime !== "" ? "Up " + SysInfo.uptime : "Up"
                        font.pixelSize: 13
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                implicitHeight: 40
                implicitWidth: btnRow.implicitWidth + 8
                radius: Theme.pill(height)
                color: Theme.surfaceContainerHighest
                Row {
                    id: btnRow
                    anchors.centerIn: parent
                    spacing: 4
                    PillButton {
                        icon: SidebarState.editToggles ? "check" : "edit"
                        size: 32
                        toggled: SidebarState.editToggles
                        onClicked: SidebarState.editToggles = !SidebarState.editToggles
                    }
                    PillButton {
                        icon: "restart_alt"
                        size: 32
                        onClicked: {
                            Quickshell.execDetached(["hyprctl", "reload"]);
                            Quickshell.reload(true);
                        }
                    }
                    PillButton {
                        icon: "tune"
                        size: 32
                        onClicked: {
                            SidebarState.hide();
                            SettingsState.open = true;
                        }
                    }
                }
            }
        }

        QuickSliders {
            id: sliders
            Layout.fillWidth: true
        }

        QuickToggles {
            id: toggles
            Layout.fillWidth: true
            Layout.fillHeight: SidebarState.editToggles
            Layout.preferredHeight: SidebarState.editToggles ? -1 : implicitHeight
        }

        NotificationList {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: root.notifMin
            visible: !SidebarState.editToggles
        }

        BottomGroup {
            id: bottom
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(56, Math.min(implicitHeight, root.height - root.fixedHeight - root.notifMin))
            Layout.minimumHeight: Layout.preferredHeight
            visible: !SidebarState.editToggles
            forceCollapsed: root.tight
        }
    }

    Loader {
        anchors.fill: parent
        active: SidebarState.dialog === "volumeOut"
        sourceComponent: VolumeDialog {
            isSink: true
            onDismiss: SidebarState.closeDialog()
        }
    }
    Loader {
        anchors.fill: parent
        active: SidebarState.dialog === "volumeIn"
        sourceComponent: VolumeDialog {
            isSink: false
            onDismiss: SidebarState.closeDialog()
        }
    }
    Loader {
        anchors.fill: parent
        active: SidebarState.dialog === "bluetooth"
        sourceComponent: BluetoothDialog {
            onDismiss: SidebarState.closeDialog()
        }
    }
    Loader {
        anchors.fill: parent
        active: SidebarState.dialog === "wifi"
        sourceComponent: WifiDialog {
            onDismiss: SidebarState.closeDialog()
        }
    }
    Loader {
        anchors.fill: parent
        active: SidebarState.dialog === "night"
        sourceComponent: NightDialog {
            onDismiss: SidebarState.closeDialog()
        }
    }
}
