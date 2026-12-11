import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: "App volumes"
    isSubPage: true

    Repeater {
        id: list
        model: Audio.streams

        SliderRow {
            id: item
            required property var modelData
            required property int index
            readonly property real vol: modelData.audio ? modelData.audio.volume : 0
            readonly property bool muted: modelData.audio ? modelData.audio.muted : false

            first: index === 0
            last: index === list.count - 1
            icon: Audio.volumeIcon(vol, muted)
            text: Audio.streamName(modelData)
            subtext: Audio.streamDetail(modelData)
            wrapSubtext: false
            valueLabel: Math.round(vol * 100) + "%"
            disabled: muted
            value: vol
            onMoved: v => Audio.setVolume(modelData, v)

            PillButton {
                icon: item.muted ? "volume_up" : "volume_off"
                size: 40
                onClicked: Audio.setMuted(item.modelData, !item.muted)
            }
        }
    }

    Empty {
        visible: list.count === 0
        icon: "music_off"
        text: "No apps playing audio"
        subtext: "Apps show up here while they make sound"
    }
}
