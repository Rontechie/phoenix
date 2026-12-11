import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    property string wid: ""
    property var src: ({})
    property bool controls: true

    readonly property var info: BarPrefs.widgetInfo(wid)
    readonly property string size: BarPrefs.widgetSize(wid)
    readonly property bool dragged: BarDrag.active && JSON.stringify(BarDrag.src) === JSON.stringify(src)

    implicitHeight: 44
    implicitWidth: row.implicitWidth + 16
    radius: Theme.pill(height)
    color: Theme.secondaryContainer
    opacity: dragged ? 0.35 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

    BarDragArea {
        anchors.fill: parent
        src: root.src
        label: root.info.label
        icon: root.info.icon
    }

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 6
        spacing: 6

        MaterialIcon {
            text: "drag_indicator"
            size: 18
            color: Theme.m3onSecondaryContainer
            opacity: 0.55
        }
        MaterialIcon {
            text: root.info.icon
            size: 20
            color: Theme.m3onSecondaryContainer
        }
        Body {
            Layout.maximumWidth: 150
            text: root.info.label
            elide: Text.ElideRight
            font.pixelSize: 13
            color: Theme.m3onSecondaryContainer
        }
        PillButton {
            visible: root.controls
            size: 28
            icon: "format_size"
            label: BarPrefs.sizeInfo(root.size).short
            toggled: root.size !== ""
            onClicked: BarPrefs.setWidgetSize(root.wid, BarPrefs.nextSize(root.size))
        }
        PillButton {
            visible: root.controls && root.src.k === "entry"
            size: 28
            icon: "add_box"
            onClicked: BarPrefs.makeGroup(root.src.zone, root.src.i)
        }
        PillButton {
            visible: root.controls
            size: 28
            icon: "close"
            onClicked: {
                if (root.src.k === "item") BarPrefs.removeFromGroup(root.src.zone, root.src.i, root.src.ii);
                else BarPrefs.removeEntry(root.src.zone, root.src.i);
            }
        }
    }
}
