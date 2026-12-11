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
    title: "Screen frame"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "crop_free"
        text: "Screen frame"
        subtext: "A border around every screen with rounded inner corners"
        checked: Prefs.screenFrame
        onToggled: v => Prefs.screenFrame = v
    }
    StepperRow {
        icon: "border_outer"
        text: "Thickness"
        subtext: "Width of the border on every edge"
        disabled: !Prefs.screenFrame
        value: Prefs.screenFrameSize
        from: 2
        to: 48
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.screenFrameSize = v
    }
    StepperRow {
        icon: "rounded_corner"
        text: "Corner radius"
        subtext: "Inner corners. Follows the Rounding setting, so Sharp makes them square"
        disabled: !Prefs.screenFrame
        value: Prefs.screenFrameRadius
        from: 0
        to: 64
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.screenFrameRadius = v
    }
    SelectRow {
        icon: "palette"
        text: "Colour"
        subtext: "Surface matches the shell, Black looks like a bezel"
        disabled: !Prefs.screenFrame
        current: Prefs.screenFrameColor
        options: [
            { label: "Surface", value: "surface" },
            { label: "Black", value: "black" },
            { label: "Accent", value: "accent" }
        ]
        onPicked: v => Prefs.screenFrameColor = v
    }
    ToggleRow {
        icon: "aspect_ratio"
        text: "Reserve space"
        subtext: "Keep windows, the bar and the dock inside the frame. Turn off to draw it over them"
        disabled: !Prefs.screenFrame
        checked: Prefs.screenFrameReserve
        onToggled: v => Prefs.screenFrameReserve = v
    }
    SelectRow {
        last: true
        icon: "layers"
        text: "Layer"
        subtext: "Overlay draws the frame above fullscreen windows"
        disabled: !Prefs.screenFrame
        current: Prefs.screenFrameLayer
        options: [
            { label: "Top", value: "top" },
            { label: "Overlay", value: "overlay" }
        ]
        onPicked: v => Prefs.screenFrameLayer = v
    }
}
