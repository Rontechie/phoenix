import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme

Rectangle {
    id: root
    radius: Theme.radiusMd
    color: Theme.surfaceContainer
    clip: true

    property bool forceCollapsed: false
    readonly property bool collapsed: Prefs.sidebarCollapsed || forceCollapsed
    readonly property var tabs: [
        { name: "Calendar", icon: "calendar_month" },
        { name: "To do", icon: "done_outline" },
        { name: "Timer", icon: "schedule" }
    ]

    implicitHeight: collapsed ? 56 : 350
    Behavior on implicitHeight {
        SpringAnimation { spring: Theme.springStiffness; damping: Theme.springDamping; epsilon: 0.3 }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 16
        spacing: 12
        opacity: root.collapsed ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

        PillButton {
            icon: "keyboard_arrow_up"
            size: 36
            onClicked: Prefs.sidebarCollapsed = false
        }
        SText {
            Layout.fillWidth: true
            text: Qt.formatDate(new Date(), "ddd, d MMM") + "   •   " + Todo.remaining + (Todo.remaining === 1 ? " task" : " tasks")
            font.pixelSize: 16
            elide: Text.ElideRight
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 8
        opacity: root.collapsed ? 0 : 1
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

        Column {
            Layout.alignment: Qt.AlignTop
            Layout.fillHeight: true
            spacing: 6

            PillButton {
                icon: "keyboard_arrow_down"
                size: 36
                onClicked: Prefs.sidebarCollapsed = true
            }
            Item { width: 1; height: 20 }
            Repeater {
                model: root.tabs
                Column {
                    id: railItem
                    required property var modelData
                    required property int index
                    spacing: 2
                    width: 56
                    PillButton {
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon: railItem.modelData.icon
                        size: 44
                        toggled: Prefs.sidebarTab === railItem.index
                        onClicked: Prefs.sidebarTab = railItem.index
                    }
                    SText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: railItem.modelData.name
                        font.pixelSize: 11
                        color: Prefs.sidebarTab === railItem.index ? Theme.m3onSurface : Theme.m3onSurfaceVariant
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Loader {
                anchors.fill: parent
                active: Prefs.sidebarTab === 0
                visible: active
                sourceComponent: CalendarTab {}
            }
            Loader {
                anchors.fill: parent
                active: Prefs.sidebarTab === 1
                visible: active
                sourceComponent: TodoTab {}
            }
            Loader {
                anchors.fill: parent
                active: Prefs.sidebarTab === 2
                visible: active
                sourceComponent: TimerTab {}
            }
        }
    }
}
