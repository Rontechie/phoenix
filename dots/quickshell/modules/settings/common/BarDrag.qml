pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property bool active: false
    property var src: ({})
    property string label: ""
    property string icon: ""
    property bool isGroup: false
    property real x: 0
    property real y: 0

    signal dropRequested()

    function begin(source, text, symbol, group, px, py): void {
        src = source;
        label = text;
        icon = symbol;
        isGroup = group;
        x = px;
        y = py;
        active = true;
    }
    function move(px, py): void {
        x = px;
        y = py;
    }
    function finish(): void {
        dropRequested();
        active = false;
    }
    function cancel(): void { active = false; }
}
