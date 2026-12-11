import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

import Quickshell.Services.Mpris

PageBase {
    id: root
    title: "Services"
    isSubPage: true

    readonly property var players: [{ label: "Auto", value: "" }].concat(
        [...new Set(Mpris.players.values.map(p => p.identity).filter(i => i))].map(i => ({ label: i, value: i })))

    SectionHeader { first: true; text: "Polling" }

    StepperRow {
        first: true
        icon: "monitoring"
        text: "System stats refresh"
        subtext: "How often CPU, memory and disk update"
        value: Prefs.statsIntervalSec
        from: 1
        to: 10
        suffix: " s"
        onMoved: v => Prefs.statsIntervalSec = v
    }
    StepperRow {
        last: true
        icon: "wifi_find"
        text: "Wi-Fi rescan"
        subtext: "How often available networks are rescanned while the Network page is open"
        value: Prefs.wifiRescanSec
        from: 5
        to: 120
        stepSize: 5
        suffix: " s"
        onMoved: v => Prefs.wifiRescanSec = v
    }

    SectionHeader { text: "Media" }

    SelectRow {
        first: true
        last: true
        icon: "play_circle"
        text: "Default player"
        subtext: "Preferred player when several are open and none is playing"
        current: Prefs.defaultPlayer
        options: root.players
        onPicked: v => Prefs.defaultPlayer = v
    }

    SectionHeader { text: "Input" }

    StepperRow {
        first: true
        last: true
        icon: "volume_up"
        text: "Volume step"
        subtext: "How much one scroll over the bar's volume changes it"
        value: Prefs.volumeStep
        from: 1
        to: 10
        suffix: " %"
        onMoved: v => Prefs.volumeStep = v
    }

    SectionHeader { text: "Authentication" }

    ToggleRow {
        first: true
        last: true
        icon: "lock"
        text: "Dim the screen for password prompts"
        subtext: "The shell asks for your password when an app needs admin rights (polkit). Needs to be the only polkit agent running"
        checked: Prefs.polkitDim
        onToggled: v => Prefs.polkitDim = v
    }
}
