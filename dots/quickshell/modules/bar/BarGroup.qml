import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme

Capsule {
    id: root
    required property var entry
    property var ctx: null

    readonly property bool grouped: entry && entry.type === "group"
    readonly property var ids: !entry ? [] : grouped ? entry.items : [entry.id]
    readonly property bool seg: Prefs.barSegments
    readonly property bool bareSolo: !grouped && ["window", "media", "clock"].indexOf(ids[0]) >= 0
    readonly property bool groupPill: grouped && seg && BarPrefs.groupPill
    readonly property string groupSize: grouped ? (entry.size || "") : ""
    readonly property real g: BarPrefs.groupScale(groupSize)

    readonly property var shownIds: ids.filter(i => ctx && ctx.widgetShown(i))
    readonly property bool shown: shownIds.length > 0

    function roundEdge(id) { return ["launcher", "workspaces", "buttons", "media", "clock"].indexOf(id) >= 0; }
    readonly property bool textOnly: shownIds.every(i => !roundEdge(i))
    function edgePad(id) {
        if (bareSolo) return 0;
        if (seg) return groupPill ? Math.round(4 * g) : 0;
        return Math.round((roundEdge(id) ? 4 : 12) * g);
    }
    readonly property real tallest: shownIds.reduce((h, id) => Math.max(h, Math.round((groupPill ? 32 : 40) * BarPrefs.scaleFor(id, groupSize))), 0)
    implicitHeight: Math.max(groupPill ? 16 : 24, tallest + (groupPill ? 2 * Math.round(4 * g) : 0))

    padL: edgePad(shownIds.length ? shownIds[0] : "")
    padR: edgePad(shownIds.length ? shownIds[shownIds.length - 1] : "")
    spacing: seg ? Prefs.barSegmentGap : Math.round((textOnly ? 12 : 6) * g)
    color: bareSolo ? "transparent"
        : groupPill ? Config.fade(BarPrefs.groupBg, Prefs.barCapsuleOpacity)
        : seg ? "transparent"
        : Config.fade(BarPrefs.capsuleBg, Prefs.barCapsules ? Prefs.barCapsuleOpacity : 0)
    border.width: bareSolo ? 0 : (groupPill || !seg) ? Prefs.barModuleBorder : 0

    clickable: !bareSolo && ids.indexOf("volume") >= 0
    onClicked: SidebarState.toggle()

    Repeater {
        model: root.ids
        BarWidget {
            required property string modelData
            wid: modelData
            ctx: root.ctx
            grouped: root.grouped
            inPill: root.groupPill
            bare: root.bareSolo
            k: BarPrefs.scaleFor(modelData, root.groupSize)
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
