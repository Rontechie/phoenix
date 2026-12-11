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
    title: "Clock"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "schedule"
        text: "Show clock"
        subtext: "The time capsule at the end of the bar"
        checked: Prefs.showClock
        onToggled: v => Prefs.showClock = v
    }
    ToggleRow {
        icon: "timer"
        text: "Show seconds"
        subtext: "Updates every second"
        disabled: !Prefs.showClock
        checked: Prefs.clockSeconds
        onToggled: v => Prefs.clockSeconds = v
    }
    SelectRow {
        icon: "style"
        text: "Clock style"
        subtext: BarPrefs.style === "notch" ? "Default is the plain capsule. The others show the time and date together. Notch is a tab hanging from the bar's edge"
            : "Default is the plain capsule. The others show the time and date together. Notch needs the notch bar style"
        disabled: !Prefs.showClock
        current: BarPrefs.clockStyle
        options: {
            const o = [
                { label: "Default", value: "default" },
                { label: "Classic", value: "classic" },
                { label: "Badge", value: "badge" },
                { label: "Material", value: "material" },
                { label: "Pill", value: "pill" }
            ];
            if (BarPrefs.style === "notch") o.push({ label: "Notch", value: "notch" });
            return o;
        }
        onPicked: v => Prefs.clockStyle = v
    }
    SliderRow {
        icon: "format_size"
        text: "Clock size"
        subtext: "Scales the text of the clock styles"
        disabled: !Prefs.showClock || BarPrefs.clockStyle === "default"
        valueLabel: Math.round(Prefs.clockScale * 100) + "%"
        value: Prefs.clockScale
        from: 0.6
        to: 1.4
        onMoved: v => Prefs.clockScale = Math.round(v * 20) / 20
    }
    ToggleRow {
        icon: "calendar_today"
        text: "Show the date in the clock"
        subtext: "Replaces the date segment of the status group while a style is active"
        disabled: !Prefs.showClock || BarPrefs.clockStyle === "default"
        checked: Prefs.clockShowDate
        onToggled: v => Prefs.clockShowDate = v
    }
    SelectRow {
        last: true
        text: "Clock format"
        subtext: "Also used by the desktop clock widget where it applies"
        current: Prefs.clockFormat
        options: [
            { label: "Auto", value: "auto" },
            { label: "12-hour", value: "12" },
            { label: "24-hour", value: "24" }
        ]
        onPicked: v => Prefs.clockFormat = v
    }
}
