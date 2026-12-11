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
    title: "Dashboard"
    isSubPage: true

    SectionHeader { first: true; text: "Open it" }

    ToggleRow {
        first: true
        icon: "touch_app"
        text: "Open on click"
        subtext: "Clicking the bar's clock, date or battery opens the dashboard"
        checked: Prefs.dashOnClick
        onToggled: v => Prefs.dashOnClick = v
    }
    InfoRow {
        last: true
        icon: "dashboard"
        text: "qs -c phoenix ipc call dashboard toggle"
        subtext: "Bind it to a key, for example: bind = SUPER, D, exec, qs -c phoenix ipc call dashboard toggle. Esc or a click outside closes it"
    }

    SectionHeader { text: "Cards" }

    Repeater {
        model: [
            { id: "calendar", icon: "calendar_month", text: "Calendar", sub: "Month view, scroll to change month" },
            { id: "clock", icon: "schedule", text: "Clock", sub: "" },
            { id: "user", icon: "person", text: "User", sub: "Avatar from ~/.face, host, distro, uptime" },
            { id: "cpu", icon: "memory", text: "CPU", sub: "Usage with a trend" },
            { id: "memory", icon: "developer_board", text: "Memory", sub: "" },
            { id: "disk", icon: "hard_drive", text: "Disk", sub: "Root filesystem" },
            { id: "battery", icon: "battery_full", text: "Battery", sub: "Only on laptops" },
            { id: "media", icon: "music_note", text: "Media player", sub: "Now playing with seek bar" }
        ]

        ToggleRow {
            required property var modelData
            required property int index
            first: index === 0
            last: index === 7
            icon: modelData.icon
            text: modelData.text
            subtext: modelData.sub
            checked: DashboardState.cardOn(modelData.id)
            onToggled: v => DashboardState.setCard(modelData.id, v)
        }
    }

    SectionHeader { text: "Clock card" }

    SelectRow {
        first: true
        icon: "schedule"
        text: "Style"
        current: Prefs.dashClockAnalog ? "analog" : "digital"
        options: [
            { label: "Digital", value: "digital" },
            { label: "Analog", value: "analog" }
        ]
        onPicked: v => Prefs.dashClockAnalog = v === "analog"
    }
    ToggleRow {
        last: true
        icon: "today"
        text: "Show date"
        checked: Prefs.dashClockDate
        onToggled: v => Prefs.dashClockDate = v
    }

    SectionHeader { text: "Calendar card" }

    ToggleRow {
        first: true
        last: true
        icon: "weekend"
        text: "Highlight weekends"
        checked: Prefs.dashWeekends
        onToggled: v => Prefs.dashWeekends = v
    }
}
