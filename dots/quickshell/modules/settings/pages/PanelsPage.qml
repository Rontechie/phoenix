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
    title: "Panels"

    NavRow {
        first: true
        icon: "dock_to_bottom"
        text: "Taskbar"
        subtext: "Style, position, what the bar shows"
        value: BarPrefs.style.charAt(0).toUpperCase() + BarPrefs.style.slice(1)
        onClicked: SettingsState.push("BarPage")
    }
    NavRow {
        icon: "dashboard"
        text: "Dashboard"
        subtext: "Clock, calendar, system stats and media in one popout"
        value: DashboardState.open ? "Open" : ""
        onClicked: SettingsState.push("DashboardPage")
    }
    NavRow {
        icon: "dock_to_bottom"
        text: "Dock"
        subtext: "Pinned and running apps, position, effects"
        value: Prefs.showDock ? "On" : "Off"
        onClicked: SettingsState.push("DockPage")
    }
    NavRow {
        icon: "widgets"
        text: "Desktop widgets"
        subtext: "Clock, calendar, stats, media"
        onClicked: SettingsState.push("WidgetsPage")
    }
    NavRow {
        icon: "apps"
        text: "Launcher"
        subtext: "Command the bar button runs"
        value: Prefs.launcher.split(" ")[0]
        onClicked: SettingsState.push("LauncherPage")
    }
    NavRow {
        icon: "rounded_corner"
        text: "Screen frame"
        subtext: "Border around the screen with rounded inner corners"
        value: Prefs.screenFrame ? "On" : "Off"
        onClicked: SettingsState.push("FramePage")
    }
    NavRow {
        last: true
        icon: "pip"
        text: "On-screen display"
        subtext: "A notch that drops down when volume or brightness changes"
        value: Prefs.osdEnabled ? "On" : "Off"
        onClicked: SettingsState.push("OsdPage")
    }
}
