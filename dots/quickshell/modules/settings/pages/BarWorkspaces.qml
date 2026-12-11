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
    title: "Workspaces"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "workspaces"
        text: "Show workspaces"
        checked: Prefs.showWorkspaces
        onToggled: v => Prefs.showWorkspaces = v
    }
    SelectRow {
        icon: "style"
        text: "Style"
        subtext: "Field is an outlined box with an accent underline. Shapes draws plain Material shapes, the active one morphs as it moves"
        disabled: !Prefs.showWorkspaces
        current: Prefs.workspaceStyle
        options: [
            { label: "Pill", value: "pill" },
            { label: "Field", value: "field" },
            { label: "Shapes", value: "shapes" }
        ]
        onPicked: v => Prefs.workspaceStyle = v
    }
    StepperRow {
        text: "Shown"
        subtext: "Number of workspaces displayed"
        disabled: !Prefs.showWorkspaces
        value: Prefs.workspaceCount
        from: 1
        to: 10
        onMoved: v => Prefs.workspaceCount = v
    }
    ToggleRow {
        text: "Active number"
        subtext: "Show the number inside the active workspace"
        disabled: !Prefs.showWorkspaces
        checked: Prefs.workspaceNumbers
        onToggled: v => Prefs.workspaceNumbers = v
    }
    ToggleRow {
        text: "Sliding indicator"
        subtext: "The active pill slides and stretches to the next workspace"
        disabled: !Prefs.showWorkspaces
        checked: Prefs.workspaceSlide
        onToggled: v => Prefs.workspaceSlide = v
    }
    ToggleRow {
        last: true
        text: "Show unoccupied"
        subtext: "Show workspaces that are inactive and empty"
        disabled: !Prefs.showWorkspaces
        checked: Prefs.workspaceShowEmpty
        onToggled: v => Prefs.workspaceShowEmpty = v
    }
}
