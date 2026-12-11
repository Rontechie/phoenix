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
    title: "Active window"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "web_asset"
        text: "Show title"
        subtext: "Show the focused window's title in the bar, or Desktop when no window is focused"
        checked: Prefs.showWindowTitle
        onToggled: v => Prefs.showWindowTitle = v
    }
    StepperRow {
        last: true
        text: "Maximum width"
        subtext: "Longer titles are cut off with …"
        disabled: !Prefs.showWindowTitle
        value: Prefs.windowTitleMax
        from: 100
        to: 500
        stepSize: 20
        suffix: " px"
        onMoved: v => Prefs.windowTitleMax = v
    }
}
