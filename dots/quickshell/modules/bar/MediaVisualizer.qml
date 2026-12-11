import QtQuick
import qs.config
import qs.services
import qs.theme

Item {
    id: root

    property color color: Theme.primary
    property int count: 28
    property real barWidth: 3
    property real gap: 2.5
    property real maxHeight: 20
    property real minHeight: 3

    implicitWidth: count * barWidth + (count - 1) * gap
    implicitHeight: maxHeight

    readonly property bool useFake: !Cava.available
    property var fake: []

    Component.onCompleted: Cava.watching++
    Component.onDestruction: Cava.watching--

    function zeros() {
        const z = [];
        for (let i = 0; i < count; i++) z.push(0);
        return z;
    }
    Connections {
        target: Media
        function onPlayingChanged() { if (!Media.playing) root.fake = root.zeros(); }
    }

    Timer {
        interval: 70
        repeat: true
        running: root.useFake && Media.playing
        onTriggered: {
            const next = [];
            for (let i = 0; i < root.count; i++) {
                const mid = (root.count - 1) / 2;
                const env = 1 - 0.55 * Math.abs(i - mid) / mid;
                const target = (0.2 + 0.8 * Math.random()) * env;
                const cur = root.fake[i] ?? 0;
                next.push(cur + (target - cur) * 0.5);
            }
            root.fake = next;
        }
    }

    Repeater {
        model: root.count

        Rectangle {
            required property int index
            readonly property real v: root.useFake
                ? (root.fake[index] ?? 0)
                : (Cava.values[Math.floor(index * Cava.bars / root.count)] ?? 0)

            x: index * (root.barWidth + root.gap)
            width: root.barWidth
            height: root.minHeight + Math.max(0, Math.min(1, v)) * (root.maxHeight - root.minHeight)
            anchors.verticalCenter: parent.verticalCenter
            radius: width / 2
            color: root.color
            opacity: Media.playing ? 1 : 0.4

            Behavior on height { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }
}
