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
    title: "Dock"
    isSubPage: true

    SectionHeader { first: true; text: "Behaviour" }

    ToggleRow {
        first: true
        icon: "dock_to_bottom"
        text: "Show the dock"
        subtext: "Or: qs -c phoenix ipc call dock toggle"
        checked: Prefs.showDock
        onToggled: v => Prefs.showDock = v
    }
    SelectRow {
        icon: "open_with"
        text: "Position"
        current: Prefs.dockPosition
        options: [
            { label: "Bottom", value: "bottom" },
            { label: "Top", value: "top" },
            { label: "Left", value: "left" },
            { label: "Right", value: "right" }
        ]
        onPicked: v => Prefs.dockPosition = v
    }
    SelectRow {
        icon: "align_horizontal_center"
        text: "Alignment"
        subtext: "Where the dock sits along its edge"
        current: Prefs.dockAlignment
        options: [
            { label: "Start", value: "start" },
            { label: "Center", value: "center" },
            { label: "End", value: "end" }
        ]
        onPicked: v => Prefs.dockAlignment = v
    }
    ToggleRow {
        icon: "visibility_off"
        text: "Auto-hide"
        subtext: "Slide away while a window is on the workspace. Touch the screen edge to bring it back"
        checked: Prefs.dockAutoHide
        onToggled: v => Prefs.dockAutoHide = v
    }
    ToggleRow {
        icon: "auto_awesome"
        text: "Intelligent hide"
        subtext: "Same trigger as auto-hide, but only hides when a window is actually in the way"
        checked: Prefs.dockIntelligentHide
        onToggled: v => Prefs.dockIntelligentHide = v
    }
    ToggleRow {
        last: true
        icon: "monitor"
        text: "Show on all monitors"
        checked: Prefs.dockAllMonitors
        onToggled: v => Prefs.dockAllMonitors = v
    }

    SectionHeader { text: "Size and spacing" }

    StepperRow {
        first: true
        icon: "photo_size_select_large"
        text: "Icon size"
        value: Prefs.dockIconSize
        from: 20
        to: 96
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.dockIconSize = v
    }
    SliderRow {
        icon: "zoom_in"
        text: "Scale"
        subtext: "Scales the whole dock, 4K screens usually want 1.5"
        valueLabel: Prefs.dockScale.toFixed(2) + "x"
        value: Prefs.dockScale
        from: 0.6
        to: 2
        onMoved: v => Prefs.dockScale = Math.round(v * 20) / 20
    }
    StepperRow {
        icon: "border_outer"
        text: "Distance from screen edge"
        value: Prefs.dockMargin
        from: 0
        to: 40
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.dockMargin = v
    }
    StepperRow {
        icon: "padding"
        text: "Padding"
        value: Prefs.dockPadding
        from: 0
        to: 32
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.dockPadding = v
    }
    StepperRow {
        last: true
        icon: "space_bar"
        text: "Icon spacing"
        value: Prefs.dockSpacing
        from: 0
        to: 32
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.dockSpacing = v
    }

    SectionHeader { text: "Look" }

    ToggleRow {
        first: true
        icon: "rounded_corner"
        text: "Background"
        subtext: "Off leaves just the icons floating"
        checked: Prefs.dockBackground
        onToggled: v => Prefs.dockBackground = v
    }
    SliderRow {
        icon: "opacity"
        text: "Background opacity"
        disabled: !Prefs.dockBackground || Prefs.dockGlass
        valueLabel: Math.round(Prefs.dockOpacity * 100) + "%"
        value: Prefs.dockOpacity
        from: 0.2
        to: 1
        onMoved: v => Prefs.dockOpacity = Math.round(v * 100) / 100
    }
    ToggleRow {
        icon: "border_style"
        text: "Border"
        disabled: !Prefs.dockBackground || Prefs.dockGlass
        checked: Prefs.dockBorder
        onToggled: v => Prefs.dockBorder = v
    }
    SelectRow {
        icon: "fiber_manual_record"
        text: "Running indicator"
        current: Prefs.dockIndicator
        options: [
            { label: "Dot", value: "circle" },
            { label: "Line", value: "line" }
        ]
        onPicked: v => Prefs.dockIndicator = v
    }
    ToggleRow {
        icon: "water_drop"
        text: "Liquid glass"
        subtext: "Frosted, refracting backdrop sampled from the wallpaper"
        disabled: !Prefs.dockBackground
        checked: Prefs.dockGlass
        onToggled: v => Prefs.dockGlass = v
    }
    ToggleRow {
        icon: "flare"
        text: "Glass shimmer"
        subtext: "An occasional light sweep across the glass"
        disabled: !Prefs.dockGlass || !Prefs.dockBackground
        checked: Prefs.dockGlassShimmer
        onToggled: v => Prefs.dockGlassShimmer = v
    }
    ToggleRow {
        icon: "ads_click"
        text: "Glass droplet"
        subtext: "A magnifying droplet that follows the pointer"
        disabled: !Prefs.dockGlass || !Prefs.dockBackground
        checked: Prefs.dockGlassDroplet
        onToggled: v => Prefs.dockGlassDroplet = v
    }
    StepperRow {
        last: true
        icon: "circle"
        text: "Droplet size"
        disabled: !Prefs.dockGlass || !Prefs.dockGlassDroplet || !Prefs.dockBackground
        value: Prefs.dockDropletSize
        from: 10
        to: 40
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.dockDropletSize = v
    }

    SectionHeader { text: "Effects" }

    SelectRow {
        first: true
        icon: "animation"
        text: "Launch animation"
        subtext: "What an icon does while its app starts"
        current: Prefs.dockLaunchStyle
        options: [
            { label: "Bounce", value: "bounce" },
            { label: "Pulse", value: "pulse" },
            { label: "Wiggle", value: "wiggle" },
            { label: "None", value: "none" }
        ]
        onPicked: v => Prefs.dockLaunchStyle = v
    }
    ToggleRow {
        last: true
        icon: "cloud"
        text: "Poof"
        subtext: "A puff of smoke when an icon leaves the dock"
        checked: Prefs.dockPoof
        onToggled: v => Prefs.dockPoof = v
    }

    SectionHeader { text: "Style and features" }

    ToggleRow {
        first: true
        icon: "view_week"
        text: "Islands style"
        subtext: "Separate surfaces for modules and apps"
        disabled: !Prefs.dockBackground
        checked: Prefs.dockIslands
        onToggled: v => Prefs.dockIslands = v
    }
    StepperRow {
        icon: "space_bar"
        text: "Gap between islands"
        disabled: !Prefs.dockIslands
        value: Prefs.dockIslandGap
        from: 2
        to: 32
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.dockIslandGap = v
    }
    ToggleRow {
        icon: "preview"
        text: "Window previews"
        subtext: "Hover a running app to see its windows"
        checked: Prefs.dockPreview
        onToggled: v => Prefs.dockPreview = v
    }
    ToggleRow {
        last: true
        icon: "notifications"
        text: "Notification badges"
        checked: Prefs.dockBadges
        onToggled: v => Prefs.dockBadges = v
    }

    SectionHeader { text: "Magnification" }

    ToggleRow {
        first: true
        icon: "search"
        text: "Magnify on hover"
        subtext: "Icons swell around the pointer and push their neighbours aside"
        checked: Prefs.dockMagnification
        onToggled: v => Prefs.dockMagnification = v
    }
    SliderRow {
        icon: "zoom_in"
        text: "Magnification"
        disabled: !Prefs.dockMagnification
        valueLabel: Prefs.dockMagnificationScale.toFixed(2) + "x"
        value: Prefs.dockMagnificationScale
        from: 1.1
        to: 2
        onMoved: v => Prefs.dockMagnificationScale = Math.round(v * 20) / 20
    }
    SliderRow {
        icon: "adjust"
        text: "Reach"
        subtext: "How many icons either side react"
        disabled: !Prefs.dockMagnification
        valueLabel: Prefs.dockMagnificationRadius.toFixed(2)
        value: Prefs.dockMagnificationRadius
        from: 1
        to: 4
        onMoved: v => Prefs.dockMagnificationRadius = Math.round(v * 20) / 20
    }
    SelectRow {
        icon: "show_chart"
        text: "Curve"
        current: Prefs.dockMagnificationCurve
        options: [
            { label: "Cosine", value: "cosine" },
            { label: "Gaussian", value: "gaussian" }
        ]
        onPicked: v => Prefs.dockMagnificationCurve = v
    }
    SelectRow {
        last: true
        icon: "speed"
        text: "Motion"
        current: Prefs.dockMagnificationMotion
        options: [
            { label: "Fast", value: "fast" },
            { label: "Balanced", value: "balanced" },
            { label: "Smooth", value: "smooth" }
        ]
        onPicked: v => Prefs.dockMagnificationMotion = v
    }

    SectionHeader { text: "Modules" }

    Repeater {
        model: DockState.allModules

        SelectRow {
            required property string modelData
            required property int index
            first: index === 0
            last: index === DockState.allModules.length - 1
            icon: modelData === "Launcher" ? "apps" : modelData === "Media" ? "music_note"
                : modelData === "Tray" ? "widgets" : modelData === "Wallpaper" ? "wallpaper"
                : modelData === "Weather" ? "partly_cloudy_day" : modelData === "Pin" ? "keep" : modelData === "Trash" ? "delete" : "tune"
            text: modelData === "Tray" ? "System tray" : modelData === "Media" ? "Mini player" : modelData
            current: DockState.moduleSide(modelData)
            options: [
                { label: "Off", value: "off" },
                { label: "Left", value: "left" },
                { label: "Right", value: "right" }
            ]
            onPicked: v => DockState.setModule(modelData, v)
        }
    }

    SectionHeader { text: "Pinned apps" }

    InfoRow {
        first: true
        last: true
        icon: "push_pin"
        text: DockState.pinnedApps.length + " pinned"
        subtext: "Right-click an app to pin or unpin it. Drag to reorder, drag a running app in to pin it, drag a pinned one out to remove it. Bring over your old dock with: qs -c phoenix ipc call dock importConfig \"\""
    }
}
