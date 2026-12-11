import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: "Launcher"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "apps"
        text: "Launcher button"
        subtext: "Show it in the bar"
        checked: Prefs.showLauncherBtn
        onToggled: v => Prefs.showLauncherBtn = v
    }
    TextFieldRow {
        icon: "image"
        text: "Button image"
        subtext: "Path to a picture for the bar button (png, jpg, svg ...). It sits inside the button like the default icon. Empty = the default icon"
        value: Prefs.launcherIcon
        placeholder: "~/Pictures/me.png"
        onAccepted: v => Prefs.launcherIcon = v.trim()
    }
    NavRow {
        icon: "folder_open"
        text: "Choose an image..."
        subtext: "Opens a file dialog (zenity or kdialog)"
        onClicked: iconPicker.running = true
    }
    ToggleRow {
        visible: Prefs.launcherIcon !== ""
        icon: "crop"
        text: "Fill the button"
        subtext: "Crop the image to the whole button (good for photos). Off keeps all of it inside the button"
        checked: Prefs.launcherIconFill
        onToggled: v => Prefs.launcherIconFill = v
    }
    NavRow {
        visible: Prefs.launcherIcon !== ""
        icon: "restart_alt"
        text: "Use the default icon"
        onClicked: Prefs.launcherIcon = ""
    }
    TextFieldRow {
        icon: "terminal"
        text: "Launcher command"
        subtext: "builtin, or any command (rofi, fuzzel ...). Run by the bar button and: qs -c phoenix ipc call apps launcher"
        value: Prefs.launcher
        placeholder: "builtin"
        onAccepted: v => { if (v.trim() !== "") Prefs.launcher = v.trim(); }
    }
    NavRow {
        icon: "auto_awesome"
        text: "Use the built-in launcher"
        subtext: Config.builtinLauncher ? "In use. Open it with: qs -c phoenix ipc call launcher toggle"
                                         : "Apps, run and windows with the wallpaper banner (command: builtin)"
        onClicked: Prefs.launcher = "builtin"
    }
    ToggleRow {
        icon: "image"
        text: "Wallpaper banner"
        subtext: "Show the wallpaper behind the search bar of the built-in launcher"
        checked: Prefs.launcherBanner
        onToggled: v => Prefs.launcherBanner = v
    }
    StepperRow {
        icon: "format_list_numbered"
        text: "Visible rows"
        subtext: "How many results the built-in launcher shows at once"
        value: Prefs.launcherRows
        from: 4
        to: 10
        onMoved: v => Prefs.launcherRows = v
    }
    NavRow {
        last: true
        icon: "list"
        text: "Choose from installed apps"
        onClicked: {
            SettingsState.pickTarget = "launcher";
            SettingsState.push("AppPicker");
        }
    }

    Process {
        id: iconPicker
        command: ["sh", "-c",
            "zenity --file-selection --title='Launcher button image' --file-filter='Images | *.png *.jpg *.jpeg *.webp *.svg *.gif' 2>/dev/null"
            + " || kdialog --getopenfilename \"$HOME\" 'image/*' 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "") Prefs.launcherIcon = text.trim()
        }
    }
}
