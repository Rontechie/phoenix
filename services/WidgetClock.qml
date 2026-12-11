pragma Singleton
import QtQuick
import Quickshell
import qs.config

Singleton {
    id: root

    readonly property var styles: [
        { key: "materialAnalog", label: "Material analog", aspect: 1.0, seconds: true },
        { key: "lumen", label: "Lumen", aspect: 1.0, seconds: true },
        { key: "analog", label: "Analog", aspect: 1.0, seconds: true },
        { key: "cookie", label: "Cookie", aspect: 1.0, seconds: false },
        { key: "material", label: "Material digits", aspect: 1.0, seconds: false },
        { key: "stretched", label: "Stretched", aspect: 2.1, seconds: false },
        { key: "lockscreen", label: "Lockscreen", aspect: 1.0, seconds: false },
        { key: "lockscreenWide", label: "Lockscreen wide", aspect: 2.2, seconds: false },
        { key: "digital", label: "Digital", aspect: 2.6, seconds: false },
        { key: "minimal", label: "Minimal", aspect: 2.6, seconds: false }
    ]
    function info(key) { return styles.find(s => s.key === key) ?? styles[0]; }

    readonly property bool showSeconds: Prefs.clockWidgetSeconds && info(Prefs.clockWidgetStyle).seconds

    SystemClock {
        id: clock
        enabled: Prefs.widgetClock
        precision: root.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    readonly property date now: clock.date
    readonly property bool h24: Config.use24h

    readonly property string hours: Qt.formatDateTime(now, h24 ? "HH" : "hh")
    readonly property string minutes: Qt.formatDateTime(now, "mm")
    readonly property string ampm: h24 ? "" : Qt.formatDateTime(now, "AP")
    readonly property string time: Qt.formatDateTime(now, h24 ? "HH:mm" : "h:mm")
    readonly property string dateLine: Qt.formatDateTime(now, "dddd, MMMM d").toUpperCase()
    readonly property string dateShort: Qt.formatDateTime(now, "ddd d")
}
