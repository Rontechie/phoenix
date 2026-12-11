import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    required property string zone
    required property int gi
    required property var group      

    readonly property var src: ({ k: "entry", zone: zone, i: gi })
    readonly property var items: group.items || []
    readonly property bool dragged: BarDrag.active && JSON.stringify(BarDrag.src) === JSON.stringify(src)
    readonly property bool hot: BarDrag.active && !BarDrag.isGroup && card.containsDrag

    implicitHeight: col.implicitHeight + 20
    radius: Theme.r(22)
    color: Theme.surfaceContainerHighest
    border.width: hot ? 2 : 1
    border.color: hot ? Theme.primary : Theme.outlineVariant
    opacity: dragged ? 0.35 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

    DropArea {
        id: card
        anchors.fill: parent
        keys: ["bar"]
        onEntered: drag => { if (BarDrag.isGroup) drag.accepted = false; }
        onDropped: drop => {
            if (BarDrag.isGroup) return;
            const s = BarDrag.src;
            const z = root.zone;
            const g = root.gi;
            const n = root.items.length;
            Qt.callLater(() => BarPrefs.dropAt(s, z, g, n));
        }
    }

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Item {
                Layout.fillWidth: true
                implicitHeight: 32

                BarDragArea {
                    anchors.fill: parent
                    src: root.src
                    label: "Group"
                    icon: "view_agenda"
                    isGroup: true
                }
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "drag_indicator"
                        size: 18
                        color: Theme.m3onSurfaceVariant
                    }
                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "view_agenda"
                        size: 20
                        color: Theme.m3onSurface
                    }
                    Body {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.items.length === 0 ? "Group" : "Group · " + root.items.length + (root.items.length === 1 ? " widget" : " widgets")
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                }
            }
            PillButton {
                size: 28
                icon: "format_size"
                label: BarPrefs.sizeInfo(root.group.size || "").short
                toggled: !!root.group.size
                onClicked: BarPrefs.setGroupSize(root.zone, root.gi, BarPrefs.nextSize(root.group.size || ""))
            }
            PillButton {
                visible: root.items.length > 0
                size: 28
                icon: "call_split"
                onClicked: BarPrefs.ungroup(root.zone, root.gi)
            }
            PillButton {
                size: 28
                icon: "close"
                onClicked: BarPrefs.removeEntry(root.zone, root.gi)
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: root.items

                RowLayout {
                    id: cell
                    required property string modelData
                    required property int index
                    spacing: 0
                    BarSlot {
                        zone: root.zone
                        di: root.gi
                        dii: cell.index
                        Layout.fillHeight: true
                    }
                    BarPill {
                        wid: cell.modelData
                        src: ({ k: "item", zone: root.zone, i: root.gi, ii: cell.index })
                    }
                }
            }
            BarSlot {
                zone: root.zone
                di: root.gi
                dii: root.items.length
                trailing: true
            }
            Body {
                visible: root.items.length === 0
                height: 44
                verticalAlignment: Text.AlignVCenter
                text: "Drop widgets here"
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
            }
        }
    }
}
