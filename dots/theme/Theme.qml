pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/phoenix/colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: c
            property string background: "#181211"
            property string surface: "#181211"
            property string surfaceContainerLow: "#201a19"
            property string surfaceContainer: "#251e1d"
            property string surfaceContainerHigh: "#2f2827"
            property string surfaceContainerHighest: "#3a3231"
            property string m3onSurface: "#ede0de"
            property string m3onSurfaceVariant: "#d8c2bf"
            property string outlineVariant: "#534341"
            property string primary: "#f3b7ad"
            property string m3onPrimary: "#4c2621"
            property string primaryContainer: "#6a3c35"
            property string m3onPrimaryContainer: "#ffdad4"
            property string secondaryContainer: "#5d4541"
            property string m3onSecondaryContainer: "#ffdad4"
            property string tertiary: "#e0c38c"
            property string tertiaryContainer: "#574425"
            property string m3onTertiaryContainer: "#fbdfa6"
        }
    }

    function soft(value) {
        const col = Qt.color(value);
        return Qt.hsla(Math.max(col.hslHue, 0), col.hslSaturation * (1 - Config.softness), col.hslLightness, col.a);
    }

    function raw(name) { return Qt.color(c[name]); }

    readonly property color background: soft(c.background)
    readonly property color surface: soft(c.surface)
    readonly property color surfaceContainerLow: soft(c.surfaceContainerLow)
    readonly property color surfaceContainer: soft(c.surfaceContainer)
    readonly property color surfaceContainerHigh: soft(c.surfaceContainerHigh)
    readonly property color surfaceContainerHighest: soft(c.surfaceContainerHighest)
    readonly property color m3onSurface: soft(c.m3onSurface)
    readonly property color m3onSurfaceVariant: soft(c.m3onSurfaceVariant)
    readonly property color outlineVariant: soft(c.outlineVariant)
    readonly property color primary: soft(c.primary)
    readonly property color m3onPrimary: soft(c.m3onPrimary)
    readonly property color primaryContainer: soft(c.primaryContainer)
    readonly property color m3onPrimaryContainer: soft(c.m3onPrimaryContainer)
    readonly property color secondaryContainer: soft(c.secondaryContainer)
    readonly property color m3onSecondaryContainer: soft(c.m3onSecondaryContainer)
    readonly property color tertiary: soft(c.tertiary)
    readonly property color tertiaryContainer: soft(c.tertiaryContainer)
    readonly property color m3onTertiaryContainer: soft(c.m3onTertiaryContainer)
    readonly property color error: "#f2b8b5"
    readonly property color m3onError: "#601410"

    readonly property color tile: Qt.alpha(surfaceContainer, Config.glass ? 0.62 : 0.94)
    readonly property color tileHigh: Qt.alpha(surfaceContainerHigh, Config.glass ? 0.70 : 0.97)
    readonly property color hover: Qt.alpha(m3onSurface, 0.08)
    readonly property color pressed: Qt.alpha(m3onSurface, 0.12)

    readonly property real rScale: Prefs.uiRounding
    function r(n) { return Math.round(n * rScale); }
    function pill(h) { return Math.min(h / 2, h / 2 * rScale); }

    readonly property int radiusXs: r(8)
    readonly property int radiusSm: r(12)
    readonly property int radiusMd: r(20)
    readonly property int radiusLg: r(28)
    readonly property int radiusXl: r(40)
    readonly property int gap: 10
    readonly property int pad: 16

    readonly property string fontBody: Prefs.fontBody
    readonly property string fontDisplay: Prefs.fontDisplay
    readonly property string fontIcon: "Material Symbols Rounded"

    readonly property list<real> spatial: [0.42, 1.67, 0.21, 0.90, 1, 1]
    readonly property list<real> effects: [0.34, 0.80, 0.34, 1.00, 1, 1]
    readonly property int durFast: 200
    readonly property int durMed: 400
    readonly property int durSlow: 550
    readonly property real springStiffness: 3.2
    readonly property real springDamping: 0.34
}
