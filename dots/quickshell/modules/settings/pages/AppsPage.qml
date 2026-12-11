import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: "Apps"
    isSubPage: true

    function pick(target: string): void {
        SettingsState.pickTarget = target;
        SettingsState.push("AppPicker");
    }

    SectionHeader { first: true; text: "Default applications" }

    NavRow {
        first: true
        icon: "terminal"
        text: "Terminal"
        value: Prefs.terminal
        onClicked: root.pick("terminal")
    }
    NavRow {
        icon: "folder"
        text: "File manager"
        value: Prefs.fileManager.split(" ")[0]
        onClicked: root.pick("fileManager")
    }
    NavRow {
        last: true
        icon: "apps"
        text: "Launcher"
        value: Prefs.launcher.split(" ")[0]
        onClicked: root.pick("launcher")
    }

    Body {
        Layout.fillWidth: true
        Layout.topMargin: 8
        Layout.leftMargin: 6
        wrapMode: Text.WordWrap
        elide: Text.ElideNone
        font.pixelSize: 12
        color: Theme.m3onSurfaceVariant
        text: "Bind them in Hyprland: qs -c phoenix ipc call apps terminal | files | launcher"
    }

    SectionHeader { text: "Library" }

    NavRow {
        first: true
        last: true
        icon: "apps"
        text: "All apps"
        subtext: "Browse installed apps"
        value: String(DesktopEntries.applications.values.length)
        onClicked: SettingsState.push("AllApps")
    }
}
