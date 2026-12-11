import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: "About"
    isSubPage: true

    Component.onCompleted: SysInfo.load()

    Rectangle {
        Layout.fillWidth: true
        Layout.bottomMargin: 10
        implicitHeight: 150
        radius: Theme.r(32)
        color: Theme.primaryContainer

        RowLayout {
            anchors.centerIn: parent
            spacing: 20

            Rectangle {
                Layout.preferredWidth: 84
                Layout.preferredHeight: 84
                radius: Theme.r(42)
                color: Theme.primary

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "local_fire_department"
                    size: 48
                    fill: 1
                    color: Theme.m3onPrimary
                }
            }
            ColumnLayout {
                spacing: 2
                Body {
                    text: "phoenix"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 34
                    font.weight: Font.Bold
                    color: Theme.m3onPrimaryContainer
                }
                Body {
                    text: "Material 3 Expressive shell for Hyprland"
                    font.pixelSize: 13
                    color: Theme.m3onPrimaryContainer
                }
            }
        }
    }

    SectionHeader { first: true; text: "System" }

    InfoRow { first: true; icon: "computer"; text: "Hostname"; value: SysInfo.hostname }
    InfoRow { visible: SysInfo.device !== ""; icon: "laptop"; text: "Device"; value: SysInfo.device }
    InfoRow { icon: "terminal"; text: "Distro"; value: SysInfo.distro }
    InfoRow { icon: "memory"; text: "Kernel"; value: SysInfo.kernel }
    InfoRow { icon: "developer_board"; text: "CPU"; value: SysInfo.cpu; maxValueWidth: 420 }
    InfoRow { icon: "memory_alt"; text: "Memory"; value: SysInfo.memory }
    InfoRow { last: true; icon: "timer"; text: "Uptime"; value: SysInfo.uptime }

    SectionHeader { text: "Software" }

    InfoRow { first: true; icon: "local_fire_department"; text: "Shell"; value: SysInfo.shellVersion }
    InfoRow { icon: "deployed_code"; text: "Quickshell"; value: SysInfo.qsVersion; maxValueWidth: 420 }
    InfoRow { icon: "desktop_windows"; text: "Desktop"; value: SysInfo.compositor }
    InfoRow { last: true; icon: "folder"; text: "Config"; value: SysInfo.shellPath; maxValueWidth: 420 }
}
