import QtQuick
import Quickshell.Wayland
import qs.components
import qs.theme

DockPopup {
    id: preview

    required property var windows
    required property real dockScale
    readonly property bool hovered: hover.hovered
    readonly property bool vertical: dockPosition === "left" || dockPosition === "right"
    signal done()

    implicitWidth: Math.max(1, grid.implicitWidth + 16)
    implicitHeight: Math.max(1, grid.implicitHeight + 16)

    Rectangle {
        anchors.fill: parent
        radius: Theme.r(24)
        color: Theme.surfaceContainer
        border.color: Theme.outlineVariant
        HoverHandler { id: hover }

        Grid {
            id: grid
            anchors.centerIn: parent
            columns: preview.vertical ? 1 : Math.max(1, preview.windows.length)
            spacing: 8

            Repeater {
                model: preview.visible ? preview.windows : []

                Rectangle {
                    id: card
                    required property var modelData
                    width: 220
                    height: 158
                    radius: Theme.r(18)
                    color: area.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { card.modelData.activate(); preview.done(); }
                    }
                    Text {
                        x: 10; y: 8
                        width: parent.width - 44
                        text: card.modelData.title
                        elide: Text.ElideRight
                        color: Theme.m3onSurface
                        font.family: Theme.fontBody
                        font.pixelSize: 12
                    }
                    Rectangle {
                        anchors { right: parent.right; top: parent.top; margins: 4 }
                        width: 24; height: 24; radius: 12
                        color: close.containsMouse ? Theme.error : "transparent"
                        MaterialIcon {
                            anchors.centerIn: parent
                            text: "close"
                            size: 16
                            color: close.containsMouse ? Theme.m3onError : Theme.m3onSurfaceVariant
                        }
                        MouseArea { id: close; anchors.fill: parent; hoverEnabled: true; onClicked: card.modelData.close() }
                    }
                    Item {
                        anchors { fill: parent; margins: 8; topMargin: 32 }
                        ScreencopyView {
                            anchors.centerIn: parent
                            captureSource: card.modelData
                            constraintSize: Qt.size(204, 118)
                            live: true
                        }
                    }
                }
            }
        }
    }
}
