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
    title: "Size and spacing"
    isSubPage: true

    StepperRow {
        first: true
        icon: "height"
        text: "Thickness"
        subtext: "Bar height (solid style is 4 px slimmer)"
        value: Prefs.barThickness
        from: 36
        to: 80
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.barThickness = v
    }
    ToggleRow {
        icon: "width_normal"
        text: "Width follows the bar style"
        subtext: "Island fits its content, floating and solid stretch across the screen"
        checked: Prefs.barWidth < 0
        onToggled: v => Prefs.barWidth = v ? -1 : (BarPrefs.style === "island" ? 100 : 0)
    }
    SliderRow {
        visible: Prefs.barWidth >= 0
        icon: "width_full"
        text: "Width"
        subtext: "0 touches both screen edges, 100 fits the content"
        valueLabel: Prefs.barWidth + ""
        value: Prefs.barWidth
        from: 0
        to: 100
        onMoved: v => Prefs.barWidth = Math.round(v)
    }
    StepperRow {
        icon: "border_outer"
        text: "Distance from screen edge"
        subtext: "Gap between the bar and the screen. Not used by the solid style"
        value: Prefs.barMarginEdge
        from: 0
        to: 32
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.barMarginEdge = v
    }
    StepperRow {
        icon: "padding"
        text: "Inner padding"
        subtext: "Space between the bar's ends and its first and last group"
        value: Prefs.barPadding
        from: 0
        to: 32
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.barPadding = v
    }
    StepperRow {
        icon: "space_bar"
        text: "Group spacing"
        subtext: "Space between workspaces, window title, player and status"
        value: Prefs.barSpacing
        from: 0
        to: 32
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.barSpacing = v
    }
    SelectRow {
        icon: "rounded_corner"
        text: "Corners"
        subtext: "Auto follows the bar style"
        current: Prefs.barCorners
        options: [
            { label: "Auto", value: "auto" },
            { label: "Square", value: "square" },
            { label: "Rounded", value: "rounded" },
            { label: "Pill", value: "pill" }
        ]
        onPicked: v => Prefs.barCorners = v
    }
    ToggleRow {
        last: true
        icon: "monitor"
        text: "Show on all monitors"
        subtext: "Off keeps the bar on the first monitor only"
        checked: Prefs.barAllMonitors
        onToggled: v => Prefs.barAllMonitors = v
    }
}
