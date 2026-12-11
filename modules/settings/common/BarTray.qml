import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    readonly property bool hot: BarDrag.active && BarDrag.src.k !== "tray" && area.containsDrag

    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + 24
    radius: Theme.r(24)
    color: hot ? Qt.alpha(Theme.error, 0.22) : Theme.surfaceContainerHigh
    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    BarGhost {}

    DropArea {
        id: area
        anchors.fill: parent
        keys: ["bar"]
        onDropped: drop => {
            const s = BarDrag.src;
            if (s.k === "tray") return;
            Qt.callLater(() => BarPrefs.dropAt(s, "", 0, -1));
        }
    }

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Body {
            Layout.leftMargin: 4
            text: "Not in the bar"
            font.weight: Font.Medium
        }
        Body {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            wrapMode: Text.WordWrap
            font.pixelSize: 12
            color: Theme.m3onSurfaceVariant
            text: root.hot ? "Drop to take it out of the bar"
                : BarPrefs.unplaced.length > 0 ? "Drag a widget into a zone below. Drop a pill from the bar here to remove it"
                : "Every widget is in the bar. Drop a pill here to take it out"
        }
        Flow {
            Layout.fillWidth: true
            spacing: 6
            Repeater {
                model: BarPrefs.unplaced
                BarPill {
                    required property string modelData
                    wid: modelData
                    src: ({ k: "tray", id: modelData })
                    controls: false
                }
            }
        }
    }
}
