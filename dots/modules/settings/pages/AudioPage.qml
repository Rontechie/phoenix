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
    title: "Audio"

    readonly property real outVol: Audio.sink && Audio.sink.audio ? Audio.sink.audio.volume : 0
    readonly property bool outMuted: Audio.sink && Audio.sink.audio ? Audio.sink.audio.muted : false
    readonly property real inVol: Audio.source && Audio.source.audio ? Audio.source.audio.volume : 0
    readonly property bool inMuted: Audio.source && Audio.source.audio ? Audio.source.audio.muted : false

    SectionHeader { first: true; text: "Output" }

    SliderRow {
        first: true
        icon: Audio.volumeIcon(root.outVol, root.outMuted)
        text: "Volume"
        subtext: Audio.deviceName(Audio.sink)
        valueLabel: Math.round(root.outVol * 100) + "%"
        disabled: root.outMuted || Audio.sink === null
        value: root.outVol
        onMoved: v => Audio.setVolume(Audio.sink, v)
    }
    ToggleRow {
        last: sinkList.count === 0
        text: "Muted"
        disabled: Audio.sink === null
        checked: root.outMuted
        onToggled: v => Audio.setMuted(Audio.sink, v)
    }
    Repeater {
        id: sinkList
        model: Audio.sinks

        RowBase {
            required property var modelData
            required property int index
            last: index === sinkList.count - 1
            clickable: true
            selected: modelData === Audio.sink
            icon: "speaker"
            text: Audio.deviceName(modelData)
            onClicked: Audio.makeDefaultSink(modelData)
        }
    }

    SectionHeader { text: "Input" }

    SliderRow {
        first: true
        icon: root.inMuted ? "mic_off" : "mic"
        text: "Volume"
        subtext: Audio.deviceName(Audio.source)
        valueLabel: Math.round(root.inVol * 100) + "%"
        disabled: root.inMuted || Audio.source === null
        value: root.inVol
        onMoved: v => Audio.setVolume(Audio.source, v)
    }
    ToggleRow {
        last: sourceList.count === 0
        text: "Muted"
        disabled: Audio.source === null
        checked: root.inMuted
        onToggled: v => Audio.setMuted(Audio.source, v)
    }
    Repeater {
        id: sourceList
        model: Audio.sources

        RowBase {
            required property var modelData
            required property int index
            last: index === sourceList.count - 1
            clickable: true
            selected: modelData === Audio.source
            icon: "mic"
            text: Audio.deviceName(modelData)
            onClicked: Audio.makeDefaultSource(modelData)
        }
    }

    NavRow {
        Layout.topMargin: 22
        first: true
        last: true
        icon: "tune"
        text: "App volumes"
        subtext: Audio.streams.length === 0 ? "No apps playing audio"
            : Audio.streams.length === 1 ? "1 app playing audio" : Audio.streams.length + " apps playing audio"
        onClicked: SettingsState.push("AppVolumes")
    }
}
