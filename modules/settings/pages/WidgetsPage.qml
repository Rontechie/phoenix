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
    title: "Desktop widgets"
    isSubPage: true

    SectionHeader { first: true; text: "Clock" }

    ToggleRow {
        first: true
        icon: "schedule"
        text: "Show clock"
        checked: Prefs.widgetClock
        onToggled: v => Prefs.widgetClock = v
    }
    SelectRow {
        icon: "palette"
        text: "Style"
        subtext: "Drag the clock on the desktop to move it"
        current: Prefs.clockWidgetStyle
        options: WidgetClock.styles.map(s => ({ label: s.label, value: s.key }))
        onPicked: v => Prefs.clockWidgetStyle = v
    }
    StepperRow {
        icon: "aspect_ratio"
        text: "Size"
        subtext: "Longer side of the clock"
        value: Prefs.clockWidgetSize
        from: 120
        to: 900
        stepSize: 20
        suffix: " px"
        onMoved: v => Prefs.clockWidgetSize = v
    }
    ToggleRow {
        icon: "timer"
        text: "Second hand"
        subtext: "Analog, Material analog and Lumen"
        checked: Prefs.clockWidgetSeconds
        onToggled: v => Prefs.clockWidgetSeconds = v
    }
    ToggleRow {
        icon: "lock"
        text: "Lock position"
        subtext: "Stops the clock from being dragged"
        checked: Prefs.clockWidgetLocked
        onToggled: v => Prefs.clockWidgetLocked = v
    }
    RowBase {
        last: true
        icon: "restart_alt"
        text: "Reset position"
        subtext: "Back to the top centre"
        clickable: true
        onClicked: { Prefs.clockWidgetX = -1; Prefs.clockWidgetY = -1; }
    }

    SectionHeader { text: "Widgets" }

    ToggleRow {
        first: true
        icon: "calendar_month"
        text: "Calendar"
        checked: Prefs.widgetCalendar
        onToggled: v => Prefs.widgetCalendar = v
    }
    ToggleRow {
        icon: "monitoring"
        text: "System stats"
        subtext: "CPU, memory and disk"
        checked: Prefs.widgetStats
        onToggled: v => Prefs.widgetStats = v
    }
    ToggleRow {
        icon: "music_note"
        text: "Media"
        checked: Prefs.widgetMedia
        onToggled: v => Prefs.widgetMedia = v
    }
    ToggleRow {
        last: true
        icon: "wb_twilight"
        text: "At a Glance"
        subtext: "Date, weather and a quote as plain text on the wallpaper. Drag it to move it"
        checked: Prefs.widgetGlance
        onToggled: v => Prefs.widgetGlance = v
    }

    SectionHeader { text: "At a Glance" }

    ToggleRow {
        first: true
        icon: "partly_cloudy_day"
        text: "Weather"
        disabled: !Prefs.widgetGlance
        checked: Prefs.glanceWeather
        onToggled: v => Prefs.glanceWeather = v
    }
    TextFieldRow {
        text: "City"
        subtext: "Leave empty to find you from your IP address. Weather comes from Open-Meteo and needs curl"
        disabled: !Prefs.widgetGlance || !Prefs.glanceWeather
        placeholder: "For example Singapore"
        value: Prefs.glanceCity
        onAccepted: v => Prefs.glanceCity = v.trim()
    }
    ToggleRow {
        icon: "device_thermostat"
        text: "Fahrenheit"
        disabled: !Prefs.widgetGlance || !Prefs.glanceWeather
        checked: Prefs.glanceFahrenheit
        onToggled: v => Prefs.glanceFahrenheit = v
    }
    ToggleRow {
        icon: "format_quote"
        text: "Quote of the day"
        subtext: "A new one each day, click it for another. Your own: ~/.config/phoenix/quotes.txt, one per line as quote | author"
        disabled: !Prefs.widgetGlance
        checked: Prefs.glanceQuote
        onToggled: v => Prefs.glanceQuote = v
    }
    StepperRow {
        icon: "format_size"
        text: "Text size"
        disabled: !Prefs.widgetGlance
        value: Prefs.glanceSize
        from: 18
        to: 90
        stepSize: 2
        suffix: " px"
        onMoved: v => Prefs.glanceSize = v
    }
    SelectRow {
        icon: "contrast"
        text: "Text colour"
        subtext: "White has a soft shadow. Pick dark for a light wallpaper"
        disabled: !Prefs.widgetGlance
        current: Prefs.glanceInk
        options: [
            { label: "White", value: "light" },
            { label: "Dark", value: "dark" },
            { label: "Theme", value: "theme" }
        ]
        onPicked: v => Prefs.glanceInk = v
    }
    ToggleRow {
        icon: "lock"
        text: "Lock position"
        disabled: !Prefs.widgetGlance
        checked: Prefs.glanceLocked
        onToggled: v => Prefs.glanceLocked = v
    }
    RowBase {
        last: true
        icon: "restart_alt"
        text: "Reset position"
        subtext: "Back to centred, under the clock"
        clickable: true
        onClicked: { Prefs.glanceX = -1; Prefs.glanceY = -1; }
    }
}
