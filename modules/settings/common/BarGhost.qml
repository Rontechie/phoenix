import QtQuick
import qs.components
import qs.theme

Rectangle {
    id: root

    z: 100000
    visible: BarDrag.active
    x: BarDrag.x - width / 2
    y: BarDrag.y - height / 2
    width: row.implicitWidth + 28
    height: 44
    radius: Theme.pill(height)
    color: BarDrag.isGroup ? Theme.tertiaryContainer : Theme.primary
    opacity: 0.94

    function lift(): void {
        const top = Window.contentItem;
        if (top && root.parent !== top) root.parent = top;
    }
    Component.onCompleted: lift()
    Window.onWindowChanged: lift()

    Drag.active: BarDrag.active
    Drag.keys: ["bar"]
    Drag.hotSpot.x: width / 2
    Drag.hotSpot.y: height / 2

    Connections {
        target: BarDrag
        function onDropRequested() { root.Drag.drop(); }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: BarDrag.icon
            size: 20
            color: BarDrag.isGroup ? Theme.m3onTertiaryContainer : Theme.m3onPrimary
        }
        Body {
            anchors.verticalCenter: parent.verticalCenter
            text: BarDrag.label
            font.pixelSize: 13
            font.weight: Font.Medium
            color: BarDrag.isGroup ? Theme.m3onTertiaryContainer : Theme.m3onPrimary
        }
    }
}
