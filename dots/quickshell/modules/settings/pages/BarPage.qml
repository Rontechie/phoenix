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
    title: "Taskbar"
    isSubPage: true

    SectionHeader { first: true; text: "Behaviour" }

    SelectRow {
        first: true
        icon: "dock_to_bottom"
        text: "Style"
        subtext: "Island hugs its content, floating spans the screen detached, solid is flush and square, hug joins the screen frame, notch splits it into three notches: one in each corner and one in the middle"
        current: BarPrefs.style
        options: [
            { label: "Island", value: "island" },
            { label: "Floating", value: "floating" },
            { label: "Solid", value: "solid" },
            { label: "Hug", value: "hug" },
            { label: "Notch", value: "notch" }
        ]
        onPicked: v => BarPrefs.setStyle(v)
    }
    ToggleRow {
        last: true
        icon: "vertical_align_bottom"
        text: "Bar at the bottom"
        subtext: "Move the bar from the top edge to the bottom edge"
        checked: Prefs.barAtBottom
        onToggled: v => Prefs.barAtBottom = v
    }

    SectionHeader { text: "Look" }

    NavRow {
        first: true
        icon: "dashboard_customize"
        text: "Layout"
        subtext: "Arrange widgets and groups in the left, center and right of the bar"
        onClicked: SettingsState.push("BarArrange")
    }
    NavRow {
        icon: "straighten"
        text: "Size and spacing"
        subtext: "Thickness, margins, corners, monitors"
        onClicked: SettingsState.push("BarLayout")
    }
    NavRow {
        icon: "view_week"
        text: "Segments"
        subtext: "Separate pills like a Chromebook shelf"
        onClicked: SettingsState.push("BarSegments")
    }
    NavRow {
        icon: "palette"
        text: "Appearance"
        subtext: "Opacity, border, shadow, capsules, text"
        onClicked: SettingsState.push("BarAppearance")
    }
    NavRow {
        last: true
        icon: "visibility_off"
        text: "Auto-hide and layer"
        subtext: "Hide delay, reserved space, overlay"
        onClicked: SettingsState.push("BarAutoHide")
    }

    SectionHeader { text: "Components" }

    NavRow {
        first: true
        icon: "workspaces"
        text: "Workspaces"
        subtext: "Count, numbers, empty ones"
        onClicked: SettingsState.push("BarWorkspaces")
    }
    NavRow {
        icon: "web_asset"
        text: "Active window"
        subtext: "Title display"
        onClicked: SettingsState.push("BarWindow")
    }
    NavRow {
        icon: "signal_cellular_alt"
        text: "Status"
        subtext: "Volume, battery, date"
        onClicked: SettingsState.push("BarStatus")
    }
    NavRow {
        last: true
        icon: "schedule"
        text: "Clock"
        subtext: "Time capsule"
        onClicked: SettingsState.push("BarClock")
    }

    SectionHeader { text: "Buttons" }

    ToggleRow {
        first: true
        icon: "apps"
        text: "Launcher button"
        checked: Prefs.showLauncherBtn
        onToggled: v => Prefs.showLauncherBtn = v
    }
    ToggleRow {
        icon: "wallpaper"
        text: "Wallpaper button"
        subtext: "Opens the wallpaper picker"
        checked: Prefs.showWallpaperBtn
        onToggled: v => Prefs.showWallpaperBtn = v
    }
    ToggleRow {
        icon: "tune"
        text: "Settings button"
        subtext: "If you hide it, open settings with: qs -c phoenix ipc call settings toggle"
        checked: Prefs.showSettingsBtn
        onToggled: v => Prefs.showSettingsBtn = v
    }
    ToggleRow {
        icon: "music_note"
        text: "Mini player"
        subtext: "Show what is playing while something plays"
        checked: Prefs.showMedia
        onToggled: v => Prefs.showMedia = v
    }
    ToggleRow {
        icon: "music_off"
        text: "Show \"No media\" when idle"
        subtext: "Keep the mini player on the bar and say No media while nothing plays"
        disabled: !Prefs.showMedia
        checked: Prefs.mediaIdle
        onToggled: v => Prefs.mediaIdle = v
    }
    ToggleRow {
        icon: "album"
        text: "Album cover"
        subtext: "Show the cover on the left of the mini player"
        checked: Prefs.mediaArt
        onToggled: v => Prefs.mediaArt = v
    }
    ToggleRow {
        icon: "graphic_eq"
        text: "Visualizer"
        subtext: "Bars that move with the music. Install cava for real audio levels; without it they move on their own"
        checked: Prefs.mediaVisualizer
        onToggled: v => Prefs.mediaVisualizer = v
    }
    ToggleRow {
        last: true
        icon: "web_asset"
        text: "Hover card"
        subtext: "Hover the mini player for a card with the cover, a wavy seek bar and playback controls"
        checked: Prefs.mediaHoverCard
        onToggled: v => Prefs.mediaHoverCard = v
    }
}
