import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.theme

Row {
    id: root
    required property real dockScale
    property real iconSize: 20
    spacing: 6 * dockScale
    readonly property bool wanted: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        Item {
            id: cell
            required property var modelData
            width: root.iconSize * root.dockScale
            height: width

            Image {
                anchors.fill: parent
                source: cell.modelData.icon
                sourceSize: Qt.size(48, 48)
                fillMode: Image.PreserveAspectFit
                smooth: true
                scale: m.containsMouse ? 1.15 : 1
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
            }

            QsMenuAnchor {
                id: menuAnchor
                menu: cell.modelData.menu
                anchor.item: cell
                anchor.edges: Edges.Top
                anchor.gravity: Edges.Top
            }

            MouseArea {
                id: m
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && !cell.modelData.onlyMenu) cell.modelData.activate();
                    else if (mouse.button === Qt.MiddleButton) cell.modelData.secondaryActivate();
                    else if (cell.modelData.hasMenu) menuAnchor.open();
                }
            }
        }
    }
}
