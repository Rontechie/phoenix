import QtQuick
import QtQuick.Layouts
import qs.services
import qs.theme

DropArea {
    id: root
    property string zone: ""
    property int di: 0
    property int dii: -1
    property bool trailing: false

    readonly property bool valid: BarDrag.active && !(dii >= 0 && BarDrag.isGroup)
    readonly property bool hot: valid && containsDrag

    keys: ["bar"]
    implicitWidth: BarDrag.active ? 30 : 2
    implicitHeight: (trailing && !BarDrag.active) ? 0 : 44
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight
    Behavior on implicitWidth { NumberAnimation { duration: Theme.durFast } }

    onEntered: drag => { if (!root.valid) drag.accepted = false; }
    onDropped: drop => {
        if (!root.valid) return;
        const s = BarDrag.src;
        const z = root.zone;
        const i = root.di;
        const ii = root.dii;
        Qt.callLater(() => BarPrefs.dropAt(s, z, i, ii));
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.hot ? 6 : 2
        height: parent.height - 4
        radius: width / 2
        color: root.hot ? Theme.primary : Theme.outlineVariant
        opacity: root.valid ? (root.hot ? 1 : 0.5) : 0
        Behavior on width { NumberAnimation { duration: Theme.durFast } }
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }
}
