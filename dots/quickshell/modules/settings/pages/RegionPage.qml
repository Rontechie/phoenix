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
    title: "Time & region"
    isSubPage: true

    SectionHeader { first: true; text: "Time" }

    SelectRow {
        first: true
        last: true
        icon: "schedule"
        text: "Clock format"
        subtext: "How the time is shown. Auto follows your system locale."
        current: Prefs.clockFormat
        options: [
            { label: "Auto", value: "auto" },
            { label: "12-hour", value: "12" },
            { label: "24-hour", value: "24" }
        ]
        onPicked: v => Prefs.clockFormat = v
    }

    SectionHeader { text: "Date" }

    SelectRow {
        first: true
        last: true
        icon: "calendar_today"
        text: "Date format"
        subtext: "Shown in the bar status group"
        current: Prefs.dateFormat
        options: [
            { label: Qt.formatDateTime(new Date(), "dd/MM"), value: "dd/MM" },
            { label: Qt.formatDateTime(new Date(), "MM/dd"), value: "MM/dd" },
            { label: Qt.formatDateTime(new Date(), "d MMM"), value: "d MMM" },
            { label: Qt.formatDateTime(new Date(), "ddd d"), value: "ddd d" },
            { label: Qt.formatDateTime(new Date(), "yyyy-MM-dd"), value: "yyyy-MM-dd" }
        ]
        onPicked: v => Prefs.dateFormat = v
    }
}
