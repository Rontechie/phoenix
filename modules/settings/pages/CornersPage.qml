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
    title: "Screen corners"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "rounded_corner"
        text: "Rounded screen corners"
        subtext: "Round off the corners of every screen"
        checked: Prefs.screenCorners
        onToggled: v => Prefs.screenCorners = v
    }
    StepperRow {
        icon: "straighten"
        text: "Size"
        subtext: "Corner radius. Follows the Rounding setting, so Sharp hides the corners"
        disabled: !Prefs.screenCorners
        value: Prefs.screenCornerSize
        from: 4
        to: 64
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.screenCornerSize = v
    }
    SelectRow {
        icon: "palette"
        text: "Colour"
        subtext: "Surface matches the shell, Black matches the bezel"
        disabled: !Prefs.screenCorners
        current: Prefs.screenCornerColor
        options: [
            { label: "Surface", value: "surface" },
            { label: "Black", value: "black" },
            { label: "Accent", value: "accent" }
        ]
        onPicked: v => Prefs.screenCornerColor = v
    }
    SelectRow {
        last: true
        icon: "layers"
        text: "Layer"
        subtext: "Overlay draws the corners above fullscreen windows"
        disabled: !Prefs.screenCorners
        current: Prefs.screenCornerLayer
        options: [
            { label: "Top", value: "top" },
            { label: "Overlay", value: "overlay" }
        ]
        onPicked: v => Prefs.screenCornerLayer = v
    }
}
