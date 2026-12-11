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
    title: "Segments"
    isSubPage: true

    ToggleRow {
        first: true
        last: !Prefs.barSegments
        icon: "view_week"
        text: "Segmented bar"
        subtext: "Give each part of the bar its own pill: launcher, workspaces, buttons, volume, battery and date"
        checked: Prefs.barSegments
        onToggled: v => Prefs.barSegments = v
    }
    StepperRow {
        visible: Prefs.barSegments
        icon: "space_bar"
        text: "Gap between segments"
        value: Prefs.barSegmentGap
        from: 0
        to: 16
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.barSegmentGap = v
    }
    SelectRow {
        visible: Prefs.barSegments
        icon: "rounded_corner"
        text: "Segment shape"
        current: Prefs.barSegmentShape
        subtext: "Joined rounds the outer ends of a row of segments and squares the edges that touch"
        options: [
            { label: "Joined", value: "joined" },
            { label: "Pill", value: "pill" },
            { label: "Soft corners", value: "soft" }
        ]
        onPicked: v => Prefs.barSegmentShape = v
    }
    StepperRow {
        visible: Prefs.barSegments && Prefs.barSegmentShape === "joined"
        icon: "rounded_corner"
        text: "Inner corner radius"
        subtext: "How round the touching edges are"
        value: Prefs.barSegmentInner
        from: 0
        to: 16
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.barSegmentInner = v
    }
    ToggleRow {
        last: true
        icon: "schedule"
        text: "Accent clock"
        subtext: "Off makes the clock a plain segment like the others"
        checked: Prefs.barClockAccent
        onToggled: v => Prefs.barClockAccent = v
    }
}
