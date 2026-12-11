import QtQuick
import qs.components
import qs.modules.settings
import qs.services
import qs.theme

DockPopup {
    id: menu

    required property var modelData
    required property real dockScale

    signal closeRequested()

    function poofAnchor() {
        if (!menu.panel || !menu.anchorItem) return;
        var c = menu.anchorItem.mapToItem(null, menu.anchorItem.width / 2, menu.anchorItem.height / 2);
        menu.panel.spawnPoof(c.x, c.y, menu.anchorItem.iconSource);
    }

    implicitWidth: menuContent.implicitWidth + 16 * dockScale
    implicitHeight: menuContent.implicitHeight + 12 * dockScale
    glassRadius: Theme.r(22) * dockScale

    Rectangle {
        anchors.fill: parent
        radius: Theme.r(22) * menu.dockScale
        color: menu.glass ? "transparent" : Theme.surfaceContainerLow
        border.color: menu.glass ? "transparent" : Theme.outlineVariant
        border.width: 1
    }

    component MenuAction: Rectangle {
        id: action
        required property string label
        required property string symbol
        required property color labelColor
        required property var activate

        width: 168 * menu.dockScale
        height: 32 * menu.dockScale
        radius: height / 2
        color: actionMouse.containsMouse ? Theme.secondaryContainer : "transparent"
        Behavior on color { ColorAnimation { duration: 120 } }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 10 * menu.dockScale
            spacing: 8 * menu.dockScale

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: action.symbol
                size: 18 * menu.dockScale
                color: action.labelColor
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: action.label
                color: action.labelColor
                font.pixelSize: 12.5 * menu.dockScale
                font.weight: Font.Medium
                font.family: Theme.fontBody
            }
        }

        MouseArea {
            id: actionMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (action.activate) action.activate()
        }
    }

    component MenuSeparator: Rectangle {
        width: 140 * menu.dockScale
        height: 1
        color: Qt.alpha(Theme.m3onSurface, 0.1)
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Column {
        id: menuContent
        anchors.centerIn: parent
        spacing: 2

        MenuAction {
            symbol: menu.modelData.isPinned ? "keep_off" : "keep"
            label: menu.modelData.isPinned ? "Unpin from dock" : "Pin to dock"
            labelColor: menu.modelData.isPinned ? Theme.error : Theme.primary
            activate: function() {
                if (menu.modelData.isPinned) {
                    if (!menu.modelData.isRunning) menu.poofAnchor();
                    DockState.unpinApp(menu.modelData.appId);
                } else {
                    DockState.pinApp(menu.modelData.appId);
                }
                menu.closeRequested();
            }
        }

        MenuSeparator {}

        MenuAction {
            symbol: "close"
            label: "Close application"
            labelColor: Theme.m3onSurface
            activate: function() {
                if (menu.modelData.isRunning) {
                    if (!menu.modelData.isPinned) menu.poofAnchor();
                    DockState.closeItem(menu.modelData);
                }
                menu.closeRequested();
            }
        }

        MenuSeparator {}

        MenuAction {
            symbol: "do_not_disturb_on"
            label: "Dismiss"
            labelColor: Theme.m3onSurface
            activate: function() { menu.closeRequested(); }
        }

        MenuAction {
            symbol: "tune"
            label: "Dock settings"
            labelColor: Theme.m3onSurface
            activate: function() {
                SettingsState.goTo("panels");
                SettingsState.push("DockPage");
                menu.closeRequested();
            }
        }
    }
}
