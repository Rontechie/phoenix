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
    title: "Auto-hide and layer"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "visibility_off"
        text: "Auto-hide"
        subtext: "Slide the bar away. Touch the screen edge to bring it back"
        checked: Prefs.barAutoHide
        onToggled: v => Prefs.barAutoHide = v
    }
    StepperRow {
        icon: "timer"
        text: "Hide delay"
        subtext: "How long the bar waits after the pointer leaves"
        disabled: !Prefs.barAutoHide
        value: Prefs.barAutoHideDelay
        from: 0
        to: 3000
        stepSize: 200
        suffix: " ms"
        onMoved: v => Prefs.barAutoHideDelay = v
    }
    ToggleRow {
        icon: "swap_horiz"
        text: "Show on workspace switch"
        subtext: "Briefly reveal the bar when you change workspace"
        disabled: !Prefs.barAutoHide
        checked: Prefs.barRevealOnWorkspace
        onToggled: v => Prefs.barRevealOnWorkspace = v
    }
    ToggleRow {
        icon: "aspect_ratio"
        text: "Reserve screen space"
        subtext: "Keep windows from covering the bar. Ignored while auto-hide is on"
        disabled: Prefs.barAutoHide
        checked: Prefs.barReserveSpace
        onToggled: v => Prefs.barReserveSpace = v
    }
    SelectRow {
        last: true
        icon: "layers"
        text: "Layer"
        subtext: "Overlay draws the bar above fullscreen windows"
        current: Prefs.barLayer
        options: [
            { label: "Top", value: "top" },
            { label: "Overlay", value: "overlay" }
        ]
        onPicked: v => Prefs.barLayer = v
    }
}
