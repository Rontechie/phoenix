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
    title: "Status"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "signal_cellular_alt"
        text: "Phone-style status"
        subtext: "Label, Wi-Fi icon, Bluetooth icon and a battery pill with the number inside; signal bars appear only with a cellular modem. Wi-Fi, Bluetooth and battery are separate widgets: drag them apart in Bar > Layout. Replaces the battery style below"
        checked: Prefs.phoneStatus
        onToggled: v => Prefs.phoneStatus = v
    }
    TextFieldRow {
        text: "Connection label"
        subtext: "Leave empty for automatic (5G / LTE with a modem, otherwise Wi-Fi / LAN), or type your own, for example 5G UW"
        disabled: !Prefs.phoneStatus
        placeholder: "Wi-Fi"
        value: Prefs.phoneLabel
        onAccepted: v => Prefs.phoneLabel = v.trim()
    }
    ToggleRow {
        icon: "wifi"
        text: "Wi-Fi hover card"
        subtext: "Hover the Wi-Fi widget to see the network, signal strength and whether it is Wi-Fi 6 (needs iw for the standard)"
        checked: Prefs.netHoverCard
        onToggled: v => Prefs.netHoverCard = v
    }
    ToggleRow {
        icon: "bluetooth"
        text: "Bluetooth hover card"
        subtext: "Hover the Bluetooth widget to see whether it is on, the connected devices with their battery, and to switch it on or off"
        checked: Prefs.bluetoothHoverCard
        onToggled: v => Prefs.bluetoothHoverCard = v
    }
    ToggleRow {
        icon: "monitor_heart"
        text: "System stats hover card"
        subtext: "Hover the system stats to see RAM, swap and CPU load"
        checked: Prefs.statsHoverCard
        onToggled: v => Prefs.statsHoverCard = v
    }
    ToggleRow {
        icon: "battery_full"
        text: "Battery hover card"
        subtext: "Hover the battery to see its name, health, time left until drained or full, and to switch the power profile"
        checked: Prefs.batteryHoverCard
        onToggled: v => Prefs.batteryHoverCard = v
    }
    ToggleRow {
        icon: "call_to_action"
        text: "Notch style card"
        subtext: "The Wi-Fi, Bluetooth, battery and system stats cards hang from the bar like a notch, in the bar's colour, with flared corners. They stop where the bar's flat edge ends (the notch the widget sits in, or short of a pill's rounded ends) and get narrower if they have to. Off = a detached card"
        checked: Prefs.hoverCardNotch
        onToggled: v => Prefs.hoverCardNotch = v
    }
    ToggleRow {
        icon: "volume_up"
        text: "Volume"
        subtext: "Scroll to change it, click to mute"
        checked: Prefs.showVolume
        onToggled: v => Prefs.showVolume = v
    }
    ToggleRow {
        icon: "battery_full"
        text: "Battery"
        subtext: "Only shown on laptops"
        checked: Prefs.showBattery
        onToggled: v => Prefs.showBattery = v
    }
    ToggleRow {
        icon: "percent"
        text: "Volume number"
        subtext: "Show the volume level next to the icon"
        disabled: !Prefs.showVolume
        checked: Prefs.showVolumePercent
        onToggled: v => Prefs.showVolumePercent = v
    }
    ToggleRow {
        icon: "notifications"
        text: "Notification count"
        subtext: "How many notifications are waiting, as a number in a circle. Nothing is shown when there are none. Click it to open the sidebar. If it isn't in your bar yet, drag it in from Bar > Layout"
        checked: Prefs.showNotifs
        onToggled: v => Prefs.showNotifs = v
    }
    ToggleRow {
        icon: "monitor_heart"
        text: "System stats"
        subtext: "CPU, memory and disk use in the bar, each a circle with its icon inside that fills up like liquid and turns red when it is nearly full. Click it to open the dashboard. If it isn't in your bar yet, drag it in from Bar > Layout. How often it updates is set in Services"
        checked: Prefs.showStats
        onToggled: v => Prefs.showStats = v
    }
    ToggleRow {
        icon: "memory"
        text: "CPU"
        subtext: "Processor use"
        disabled: !Prefs.showStats
        checked: Prefs.statsCpu
        onToggled: v => Prefs.statsCpu = v
    }
    ToggleRow {
        icon: "memory_alt"
        text: "Memory"
        subtext: "RAM in use"
        disabled: !Prefs.showStats
        checked: Prefs.statsMem
        onToggled: v => Prefs.statsMem = v
    }
    ToggleRow {
        icon: "hard_drive"
        text: "Disk"
        subtext: "How full the root drive is"
        disabled: !Prefs.showStats
        checked: Prefs.statsDisk
        onToggled: v => Prefs.statsDisk = v
    }
    ToggleRow {
        icon: "percent"
        text: "Stat numbers"
        subtext: "Show the percentage next to each circle"
        disabled: !Prefs.showStats
        checked: Prefs.statsNumbers
        onToggled: v => Prefs.statsNumbers = v
    }
    SelectRow {
        icon: "battery_horiz_075"
        text: "Battery style"
        subtext: "Classic and Minimal are a pill that fills like liquid, with a wave that moves while charging"
        disabled: !Prefs.showBattery
        current: Prefs.batteryStyle
        options: [
            { label: "Default", value: "default" },
            { label: "Classic", value: "classic" },
            { label: "Minimal", value: "minimal" },
            { label: "Text", value: "text" },
            { label: "Button", value: "button" }
        ]
        onPicked: v => Prefs.batteryStyle = v
    }
    ToggleRow {
        icon: "battery_full"
        text: "Battery icon"
        subtext: "Only for the styles above, not Default"
        disabled: !Prefs.showBattery || Prefs.batteryStyle === "default"
        checked: Prefs.batteryShowIcon
        onToggled: v => Prefs.batteryShowIcon = v
    }
    ToggleRow {
        icon: "percent"
        text: "Battery number"
        subtext: "Show the charge level next to the icon"
        disabled: !Prefs.showBattery
        checked: Prefs.showBatteryPercent
        onToggled: v => Prefs.showBatteryPercent = v
    }
    ToggleRow {
        last: !Prefs.showDate
        icon: "calendar_today"
        text: "Date"
        checked: Prefs.showDate
        onToggled: v => Prefs.showDate = v
    }
    SelectRow {
        visible: Prefs.showDate
        last: true
        text: "Date format"
        current: Prefs.dateFormat
        options: [
            { label: Qt.formatDateTime(new Date(), "dd/MM"), value: "dd/MM" },
            { label: Qt.formatDateTime(new Date(), "MM/dd"), value: "MM/dd" },
            { label: Qt.formatDateTime(new Date(), "d MMM"), value: "d MMM" },
            { label: Qt.formatDateTime(new Date(), "ddd d"), value: "ddd d" },
            { label: Qt.formatDateTime(new Date(), "yyyy-MM-dd"), value: "yyyy-MM-dd" }
        ]
        onPicked: v => Prefs.dateFormat = v
    }
}
