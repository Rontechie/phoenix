import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    required property string zone
    readonly property var entries: BarPrefs.layout[zone] || []
    readonly property bool hot: BarDrag.active && area.containsDrag

    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + 24
    radius: Theme.r(24)
    color: Theme.surfaceContainerHigh
    border.width: hot ? 2 : 0
    border.color: Theme.primary

    DropArea {
        id: area
        anchors.fill: parent
        keys: ["bar"]
        onDropped: drop => {
            const s = BarDrag.src;
            const z = root.zone;
            const n = root.entries.length;
            Qt.callLater(() => BarPrefs.dropAt(s, z, n, -1));
        }
    }

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Body {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                text: BarPrefs.zoneLabels[root.zone]
                font.weight: Font.Medium
            }
            PillButton {
                size: 32
                icon: "add"
                label: "Group"
                onClicked: BarPrefs.addGroup(root.zone)
            }
        }

        Flow {
            id: flow
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: root.entries

                RowLayout {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool isGroup: modelData.type === "group"
                    spacing: 0
                    width: isGroup ? flow.width : implicitWidth

                    BarSlot {
                        zone: root.zone
                        di: cell.index
                        Layout.fillHeight: true
                    }
                    Loader {
                        id: groupLoader
                        active: cell.isGroup
                        visible: active
                        Layout.fillWidth: true
                        sourceComponent: BarGroupCard {
                            width: groupLoader.width
                            zone: root.zone
                            gi: cell.index
                            group: cell.modelData
                        }
                    }
                    Loader {
                        active: !cell.isGroup
                        visible: active
                        sourceComponent: BarPill {
                            wid: cell.modelData.id
                            src: ({ k: "entry", zone: root.zone, i: cell.index })
                        }
                    }
                }
            }
            BarSlot {
                zone: root.zone
                di: root.entries.length
                trailing: true
            }
            Body {
                visible: root.entries.length === 0
                height: 44
                verticalAlignment: Text.AlignVCenter
                text: "Nothing here. Drop a widget or a group"
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
            }
        }
    }
}
