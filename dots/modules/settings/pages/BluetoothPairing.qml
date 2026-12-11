import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

import Quickshell.Bluetooth

PageBase {
    id: root
    title: "Pair new device"
    isSubPage: true

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var found: Bluetooth.devices.values
        .filter(d => !d.paired && !d.connected)
        .sort((a, b) => ((b.name || "") !== "") - ((a.name || "") !== ""))

    Component.onCompleted: { if (adapter) adapter.discovering = true; }
    Component.onDestruction: { if (adapter) adapter.discovering = false; }

    RowBase {
        first: true
        last: true
        Layout.bottomMargin: 10
        icon: "bluetooth_searching"
        iconFill: true
        text: root.adapter && root.adapter.discovering ? "Searching for devices…" : "Not searching"
        subtext: "Put the device in pairing mode. Pairing needs a BlueZ agent (for example the default one from your desktop) for PIN prompts."
        selected: root.adapter ? root.adapter.discovering : false

        PillButton {
            icon: root.adapter && root.adapter.discovering ? "stop" : "refresh"
            size: 40
            onClicked: { if (root.adapter) root.adapter.discovering = !root.adapter.discovering; }
        }
    }

    Repeater {
        id: list
        model: root.found

        RowBase {
            required property var modelData
            required property int index
            first: index === 0
            last: index === list.count - 1
            clickable: true
            disabled: modelData.pairing
            icon: "bluetooth"
            text: modelData.name || modelData.address
            subtext: modelData.pairing ? "Pairing…" : modelData.address
            onClicked: modelData.pair()
        }
    }

    Empty {
        visible: list.count === 0
        icon: "radar"
        text: "Nothing found yet"
    }
}
