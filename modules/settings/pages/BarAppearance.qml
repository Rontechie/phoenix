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
    title: "Bar appearance"
    isSubPage: true

    SectionHeader { first: true; text: "Background" }

    ToggleRow {
        first: true
        icon: "blur_off"
        text: "Transparent island"
        subtext: "With the island style the bar has no backdrop, only the widgets show. Other styles keep theirs"
        checked: Prefs.barIslandTransparent
        onToggled: v => Prefs.barIslandTransparent = v
    }
    SliderRow {
        icon: "opacity"
        text: "Background opacity"
        valueLabel: Math.round(Prefs.barOpacity * 100) + "%"
        value: Prefs.barOpacity
        from: 0.1
        to: 1
        onMoved: v => Prefs.barOpacity = Math.round(v * 20) / 20
    }
    StepperRow {
        icon: "border_style"
        text: "Border width"
        subtext: "0 keeps the default (a thin border only with glass on)"
        value: Prefs.barBorderWidth
        from: 0
        to: 4
        suffix: " px"
        onMoved: v => Prefs.barBorderWidth = v
    }
    ToggleRow {
        last: true
        icon: "shadow"
        text: "Shadow"
        subtext: "Soft drop shadow under the bar (not on the solid style)"
        checked: Prefs.barShadow
        onToggled: v => Prefs.barShadow = v
    }

    SectionHeader { text: "Capsules" }

    SelectRow {
        first: true
        icon: "format_color_fill"
        text: "Capsule colour"
        subtext: "Tonal is the quiet grey look; the others fill capsules and segment pills with a colour from your scheme"
        current: BarPrefs.capsuleColor
        options: BarPrefs.capsuleColors.map(z => ({ label: z.label, value: z.value }))
        onPicked: v => BarPrefs.setCapsuleColor(v)
    }
    ToggleRow {
        icon: "palette"
        text: "Full colour"
        subtext: "Show capsule colours at full strength, without the Softness setting muting them"
        checked: BarPrefs.capsuleFull
        onToggled: v => BarPrefs.setCapsuleFull(v)
    }

    ToggleRow {
        icon: "pill"
        text: "Capsule backgrounds"
        subtext: "The rounded tonal backgrounds behind widget groups"
        checked: Prefs.barCapsules
        onToggled: v => Prefs.barCapsules = v
    }
    SliderRow {
        visible: Prefs.barCapsules
        text: "Capsule opacity"
        valueLabel: Math.round(Prefs.barCapsuleOpacity * 100) + "%"
        value: Prefs.barCapsuleOpacity
        from: 0.1
        to: 1
        onMoved: v => Prefs.barCapsuleOpacity = Math.round(v * 20) / 20
    }
    StepperRow {
        last: true
        icon: "rounded_corner"
        text: "Module border"
        subtext: "Outline around each widget group (0 = off)"
        value: Prefs.barModuleBorder
        from: 0
        to: 4
        suffix: " px"
        onMoved: v => Prefs.barModuleBorder = v
    }

    SectionHeader { text: "Text" }

    SliderRow {
        first: true
        icon: "format_size"
        text: "Text size"
        valueLabel: Math.round(Prefs.barFontScale * 100) + "%"
        value: Prefs.barFontScale
        from: 0.8
        to: 1.4
        onMoved: v => Prefs.barFontScale = Math.round(v * 20) / 20
    }
    SelectRow {
        last: true
        icon: "format_bold"
        text: "Text weight"
        current: Prefs.barFontWeight
        options: [
            { label: "Light", value: 300 },
            { label: "Regular", value: 400 },
            { label: "Medium", value: 500 },
            { label: "Bold", value: 700 }
        ]
        onPicked: v => Prefs.barFontWeight = v
    }
}
