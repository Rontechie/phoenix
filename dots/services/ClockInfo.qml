pragma Singleton
import QtQuick
import Quickshell
import qs.config

Singleton {
    id: root

    SystemClock {
        id: clock
        precision: Prefs.clockSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    readonly property date now: clock.date
    readonly property bool h24: Config.use24h

    readonly property string hours: Qt.formatDateTime(now, h24 ? "HH" : "h")
    readonly property string minutes: Qt.formatDateTime(now, "mm")
    readonly property string seconds: Prefs.clockSeconds ? Qt.formatDateTime(now, "ss") : ""
    readonly property string ampm: h24 ? "" : Qt.formatDateTime(now, "AP")

    readonly property string time: hours + ":" + minutes + (seconds !== "" ? ":" + seconds : "")
    readonly property string timeWithAmPm: time + (ampm !== "" ? " " + ampm : "")

    readonly property string day: Qt.formatDateTime(now, "d")
    readonly property string monthShort: Qt.formatDateTime(now, "MMM")
    readonly property string weekdayShort: Qt.formatDateTime(now, "ddd")
    readonly property string fullDate: Qt.formatDateTime(now, "ddd, MMM d")     
    readonly property string shortDate: Qt.formatDateTime(now, "d MMM")         
}
