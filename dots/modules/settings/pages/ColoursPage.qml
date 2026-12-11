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
    title: "Colours"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "auto_awesome"
        text: "Dynamic colours"
        subtext: "Generate the palette from the wallpaper with matugen"
        checked: Wallpapers.theming
        onToggled: v => Wallpapers.setTheming(v)
    }
    ToggleRow {
        icon: "dark_mode"
        iconFill: true
        text: "Dark theme"
        checked: Wallpapers.dark
        onToggled: v => Wallpapers.setDark(v)
    }
    SelectRow {
        last: true
        icon: "format_paint"
        text: "Scheme"
        subtext: "How matugen turns the wallpaper into colours"
        current: Wallpapers.scheme
        options: [
            { label: "Tonal spot", value: "scheme-tonal-spot" },
            { label: "Expressive", value: "scheme-expressive" },
            { label: "Vibrant", value: "scheme-vibrant" },
            { label: "Neutral", value: "scheme-neutral" },
            { label: "Fidelity", value: "scheme-fidelity" },
            { label: "Content", value: "scheme-content" },
            { label: "Rainbow", value: "scheme-rainbow" },
            { label: "Fruit salad", value: "scheme-fruit-salad" },
            { label: "Mono", value: "scheme-monochrome" }
        ]
        onPicked: v => Wallpapers.setScheme(v)
    }

    SectionHeader { text: "Look" }

    SliderRow {
        first: true
        icon: "water_drop"
        text: "Softness"
        subtext: "Lowers colour saturation for the pastel look"
        value: Prefs.softness
        to: 0.9
        valueLabel: Math.round(Prefs.softness * 100) + "%"
        onMoved: v => Prefs.softness = Math.round(v * 20) / 20
    }
    SliderRow {
        icon: "rounded_corner"
        text: "Rounding"
        subtext: "Corner roundness of everything: bar, segments, settings, widgets and buttons. 100% is the default look"
        value: Prefs.uiRounding
        from: 0
        to: 1.5
        valueLabel: Math.round(Prefs.uiRounding * 100) + "%"
        onMoved: v => Prefs.uiRounding = Math.round(v * 20) / 20
    }
    ToggleRow {
        last: true
        icon: "blur_on"
        text: "Glass"
        subtext: "Translucent tiles. Add a Hyprland blur layerrule for phoenix-widgets and phoenix-bar"
        checked: Prefs.glass
        onToggled: v => Prefs.glass = v
    }

    SectionHeader { text: "Palette" }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 88
        radius: Theme.r(24)
        color: Theme.surfaceContainerHigh

        Row {
            anchors.centerIn: parent
            spacing: 10
            Repeater {
                model: [Theme.primary, Theme.primaryContainer, Theme.secondaryContainer, Theme.tertiary, Theme.tertiaryContainer, Theme.surfaceContainerHighest]
                Rectangle {
                    required property color modelData
                    width: 56
                    height: 56
                    radius: Theme.r(28)
                    color: modelData
                }
            }
        }
    }

    InfoRow {
        first: true
        last: true
        Layout.topMargin: 8
        visible: Wallpapers.themeBusy || Wallpapers.themeFailed
        icon: Wallpapers.themeFailed ? "error" : "sync"
        text: Wallpapers.themeBusy ? "Generating colours…" : "matugen failed"
        subtext: Wallpapers.themeFailed ? Wallpapers.themeLog : ""
    }

    RowBase {
        first: true
        last: true
        Layout.topMargin: 8
        clickable: true
        icon: "refresh"
        text: "Regenerate colours"
        subtext: "Run matugen again on the current wallpaper"
        onClicked: Wallpapers.runTheme()
    }
}
