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
    title: "Layout"
    isSubPage: true

    SliderRow {
        first: true
        icon: "format_size"
        text: "Widget size"
        subtext: "How big every widget pill is. Groups and widgets can set their own size on top of this"
        valueLabel: Math.round(BarPrefs.widgetScale * 100) + "%"
        value: BarPrefs.widgetScale
        from: 0.6
        to: 1.6
        onMoved: v => BarPrefs.setWidgetScale(Math.round(v * 20) / 20)
    }
    ToggleRow {
        icon: "align_horizontal_center"
        text: "Center the middle"
        subtext: "Keep the center zone on the middle of the bar. On the island style the narrower side gets some empty room to balance it"
        checked: BarPrefs.centerMiddle
        onToggled: v => BarPrefs.setCenterMiddle(v)
    }
    ToggleRow {
        icon: "select_all"
        text: "Group pill"
        subtext: Prefs.barSegments
            ? "Draw an outer pill around each group's segments"
            : "Turn on Segments to see it: with segments off a group is already one capsule"
        checked: BarPrefs.groupPill
        onToggled: v => BarPrefs.setGroupPill(v)
    }
    RowBase {
        last: true
        icon: "restart_alt"
        text: "Reset layout"
        subtext: BarPrefs.customLayout ? "Back to launcher, workspaces and buttons on the left, window and player in the center, status and clock on the right" : "The bar uses the default layout"
        clickable: BarPrefs.customLayout
        disabled: !BarPrefs.customLayout
        onClicked: BarPrefs.resetLayout()
    }

    SectionHeader { text: "Arrange" }

    BarTray {}

    Repeater {
        model: BarPrefs.zones
        BarZone {
            required property string modelData
            zone: modelData
        }
    }

    Body {
        Layout.fillWidth: true
        Layout.topMargin: 14
        Layout.leftMargin: 6
        wrapMode: Text.WordWrap
        font.pixelSize: 12
        color: Theme.m3onSurfaceVariant
        text: "Press and drag a pill to move it: between other pills, into another zone, or into a group. "
            + "Drop it on a group to add it at the end, or on the box above to take it out of the bar. "
            + "The size button cycles Auto, S, M, L and XL: a widget on Auto follows its group, a group on Auto is Medium, "
            + "and the bar grows taller if a large pill needs the room. "
            + "Widgets switched off on the Taskbar page keep their place but stay hidden, "
            + "and a group with nothing to show hides too."
    }
}
