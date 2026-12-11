pragma Singleton
import Quickshell

Singleton {
    readonly property bool glass: Prefs.glass
    readonly property real softness: Prefs.softness
    readonly property int workspaceCount: Prefs.workspaceCount
    readonly property bool barAtBottom: Prefs.barAtBottom
    property string barStyle: "island"
    readonly property var launcherCommand: Prefs.launcher.trim().split(/\s+/)
    readonly property bool builtinLauncher: Prefs.launcher.trim() === "builtin" || Prefs.launcher.trim() === ""
    readonly property bool clockFaceHasDate: Prefs.showClock && Prefs.clockStyle !== "default" && Prefs.clockShowDate
    readonly property bool use24h: Prefs.clockFormat === "auto"
        ? !/ap/i.test(Qt.locale().timeFormat(Locale.ShortFormat))
        : Prefs.clockFormat === "24"
    property string wallpaperDir: Quickshell.env("HOME") + "/Pictures/Wallpapers"

    function fade(c, k) { return Qt.rgba(c.r, c.g, c.b, c.a * k); }
}
