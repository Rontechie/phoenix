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
    title: "General"

    NavRow {
        first: true
        icon: "brightness_medium"
        text: "Display"
        subtext: "Brightness, gamma, night light, eye breaks"
        onClicked: SettingsState.push("DisplayPage")
    }
    NavRow {
        icon: "apps"
        text: "Apps"
        subtext: "Default apps, installed apps"
        onClicked: SettingsState.push("AppsPage")
    }
    NavRow {
        icon: "build"
        text: "Services"
        subtext: "Refresh rates, scroll step, player"
        onClicked: SettingsState.push("ServicesPage")
    }
    NavRow {
        icon: "schedule"
        text: "Time & region"
        subtext: "Clock format, date format"
        onClicked: SettingsState.push("RegionPage")
    }
    NavRow {
        last: true
        icon: "info"
        text: "About"
        subtext: "System information"
        onClicked: SettingsState.push("AboutPage")
    }
}
