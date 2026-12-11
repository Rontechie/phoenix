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
    title: "Wallpaper & style"

    readonly property bool hasWall: Prefs.wallpaperEnabled && Wallpapers.url !== ""

    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 220
        Layout.bottomMargin: 12

        RoundedImage {
            anchors.fill: parent
            visible: root.hasWall
            radius: Theme.r(28)
            source: Wallpapers.url
            decodeWidth: 900
        }
        Rectangle {
            anchors.fill: parent
            visible: !root.hasWall
            radius: Theme.r(28)
            color: Theme.surfaceContainerHighest

            Column {
                anchors.centerIn: parent
                spacing: 8
                MaterialIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Prefs.wallpaperEnabled ? "image" : "hide_image"
                    size: 44
                    color: Theme.m3onSurfaceVariant
                }
                Body {
                    text: Prefs.wallpaperEnabled ? "No wallpaper selected" : "Wallpaper disabled"
                    color: Theme.m3onSurfaceVariant
                }
            }
        }
        Rectangle {
            visible: root.hasWall
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 14
            height: 32
            width: Math.min(parent.width - 28, nameText.implicitWidth + 28)
            radius: Theme.r(16)
            color: Qt.alpha(Theme.surface, 0.82)

            Body {
                id: nameText
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: 13
                text: Wallpapers.title
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: 4
        spacing: 10

        PillButton {
            icon: "wallpaper"
            label: "Wallpapers"
            toggled: true
            enabled: Prefs.wallpaperEnabled
            opacity: enabled ? 1 : 0.45
            onClicked: SettingsState.push("WallpaperGrid")
        }
        PillButton {
            icon: "movie"
            label: "Engine"
            enabled: Prefs.wallpaperEnabled
            opacity: enabled ? 1 : 0.45
            onClicked: SettingsState.push("EngineGrid")
        }
        PillButton {
            icon: "shuffle"
            label: "Random"
            enabled: Prefs.wallpaperEnabled
            opacity: enabled ? 1 : 0.45
            onClicked: Wallpapers.randomWallpaper()
        }
        PillButton {
            icon: "palette"
            label: "Colours"
            onClicked: SettingsState.push("ColoursPage")
        }
        Item { Layout.fillWidth: true }
    }

    SectionHeader { text: "Wallpaper" }

    ToggleRow {
        first: true
        icon: "image"
        text: "Display wallpaper"
        subtext: "Turn off to let another program draw the background"
        checked: Prefs.wallpaperEnabled
        onToggled: v => Prefs.wallpaperEnabled = v
    }
    SelectRow {
        icon: "fit_screen"
        text: "Fill mode"
        current: Wallpapers.fill
        options: [
            { label: "Fill", value: "crop" },
            { label: "Fit", value: "fit" },
            { label: "Stretch", value: "stretch" }
        ]
        onPicked: v => Wallpapers.setFill(v)
    }
    SliderRow {
        icon: "brightness_6"
        text: "Dim"
        subtext: "Darken the wallpaper behind widgets"
        value: Wallpapers.dim
        to: 0.8
        valueLabel: Math.round(Wallpapers.dim * 100) + "%"
        onMoved: v => Wallpapers.setDim(v)
    }
    TextFieldRow {
        last: !resetFolder.visible
        icon: "folder"
        text: "Wallpaper folder"
        subtext: Wallpapers.total + " pictures and videos"
        value: Wallpapers.folder
        placeholder: "~/Pictures/Wallpapers"
        onAccepted: v => Wallpapers.setFolder(v)
    }
    RowBase {
        id: resetFolder
        visible: Wallpapers.folder !== Config.wallpaperDir
        last: true
        clickable: true
        icon: "restart_alt"
        text: "Reset folder"
        subtext: Config.wallpaperDir
        onClicked: Wallpapers.resetFolder()
    }
    ToggleRow {
        first: true
        last: true
        Layout.topMargin: 8
        icon: "history"
        text: "Newest first"
        subtext: "Sort the gallery by date instead of name"
        checked: Wallpapers.newestFirst
        onToggled: v => Wallpapers.setNewestFirst(v)
    }

    SectionHeader { text: "Video and Wallpaper Engine" }

    NavRow {
        first: true
        icon: "movie"
        text: "Wallpaper Engine"
        subtext: Wallpapers.engineItems.length + " projects in the Steam workshop folder"
        value: Wallpapers.engineActive ? "Playing" : ""
        onClicked: SettingsState.push("EngineGrid")
    }
    ToggleRow {
        icon: "pause_circle"
        text: "Pause playback"
        subtext: "Freeze the video wallpaper (ipc: wallpaper playpause)"
        checked: Wallpapers.videoPaused
        onToggled: v => Wallpapers.videoPaused = v
    }
    ToggleRow {
        icon: "battery_saver"
        text: "Pause on battery"
        subtext: "Video stops and Wallpaper Engine closes while unplugged"
        checked: Wallpapers.pauseBattery
        onToggled: v => Wallpapers.setPauseBattery(v)
    }
    ToggleRow {
        icon: "fullscreen"
        text: "Pause for fullscreen windows"
        subtext: "Video only; Wallpaper Engine does this itself"
        checked: Wallpapers.pauseFullscreen
        onToggled: v => Wallpapers.setPauseFullscreen(v)
    }
    StepperRow {
        icon: "speed"
        text: "Wallpaper Engine frame rate"
        value: Wallpapers.engineFps
        from: 10
        to: 144
        stepSize: 10
        suffix: " fps"
        onMoved: v => Wallpapers.setEngineFps(v)
    }
    TextFieldRow {
        last: true
        icon: "folder_open"
        text: "Workshop folder"
        subtext: "Wallpaper Engine projects"
        value: Wallpapers.engineFolder
        placeholder: "~/.local/share/Steam/steamapps/workshop/content/431960"
        onAccepted: v => Wallpapers.setEngineDir(v)
    }

    SectionHeader { text: "Slideshow" }

    ToggleRow {
        first: true
        icon: "slideshow"
        text: "Slideshow"
        subtext: "Change the wallpaper on a timer"
        checked: Wallpapers.slideshow
        onToggled: v => Wallpapers.setSlideshow(v)
    }
    StepperRow {
        icon: "timer"
        text: "Interval"
        disabled: !Wallpapers.slideshow
        value: Wallpapers.intervalMin
        from: 5
        to: 60
        stepSize: 5
        suffix: " min"
        onMoved: v => Wallpapers.setIntervalMin(v)
    }
    ToggleRow {
        last: true
        icon: "shuffle"
        text: "Shuffle"
        subtext: "Random order instead of the folder order"
        disabled: !Wallpapers.slideshow
        checked: Wallpapers.shuffle
        onToggled: v => Wallpapers.setShuffle(v)
    }

    SectionHeader { text: "Theme" }

    NavRow {
        first: true
        icon: "palette"
        text: "Colours"
        subtext: "Scheme, dark mode, softness, glass"
        value: (Wallpapers.dark ? "Dark" : "Light")
        onClicked: SettingsState.push("ColoursPage")
    }
    NavRow {
        last: true
        icon: "text_fields"
        text: "Typography"
        subtext: "Body and display fonts"
        value: Prefs.fontBody
        onClicked: SettingsState.push("TypographyPage")
    }
}
