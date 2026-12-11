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
    title: "Display"
    isSubPage: true

    function validTime(t: string): bool { return /^([01]?\d|2[0-3]):[0-5]\d$/.test(t); }
    Component.onCompleted: Brightness.refresh()

    Banner {
        text: "Night light and gamma need hyprsunset, which isn't installed"
        icon: "info"
        isError: false
        visible: !Night.installed
    }

    SectionHeader { first: true; text: "Light" }

    SliderRow {
        first: true
        visible: Brightness.available
        icon: "brightness_medium"
        text: "Brightness"
        subtext: "Screen backlight"
        valueLabel: Math.round(Brightness.value * 100) + "%"
        value: Brightness.value
        from: 0
        to: 1
        onMoved: v => Brightness.set(v)
    }
    RowBase {
        first: !Brightness.available
        visible: !Brightness.available
        icon: "brightness_medium"
        text: "Brightness"
        subtext: "No backlight found. This is normal on a desktop; monitors with their own buttons are set there"
    }
    SliderRow {
        last: true
        icon: "tonality"
        text: "Gamma"
        subtext: "Dims the picture below the backlight's lowest level. Remembered across restarts"
        valueLabel: Math.round(Night.gamma) + "%"
        value: Night.gamma
        from: Night.gammaLowerLimit
        to: 100
        onMoved: v => Night.setGamma(v)
    }

    SectionHeader { text: "Eye comfort" }

    SelectRow {
        first: true
        icon: "visibility"
        text: "Profile"
        subtext: "Night light and gamma together: Day is off, Comfort a little warm, Reading warmer and slightly dimmer, Night the warmest and dimmest"
        current: Night.profile
        options: Night.profiles.map(q => ({ label: q.label, value: q.id }))
        onPicked: v => Night.applyProfile(v)
    }
    ToggleRow {
        icon: "nightlight"
        text: "Night light"
        subtext: "Warms the colours by cutting blue light"
        checked: Night.active
        onToggled: v => Night.toggle(v)
    }
    SliderRow {
        icon: "thermostat"
        text: "Warmth"
        subtext: "Colour temperature while night light is on: lower is warmer"
        valueLabel: Prefs.nightTemp + " K"
        value: Prefs.nightTemp
        from: 1200
        to: 6500
        onMoved: v => Prefs.nightTemp = Math.round(v / 100) * 100
    }
    ToggleRow {
        icon: "schedule"
        text: "Automatic"
        subtext: "Turn night light on and off at the times below. The toggle above overrides it until the next switch"
        checked: Prefs.nightAuto
        onToggled: v => Prefs.nightAuto = v
    }
    TextFieldRow {
        visible: Prefs.nightAuto
        icon: "bedtime"
        text: "From"
        subtext: "24-hour time, like 19:00"
        value: Prefs.nightFrom
        placeholder: "19:00"
        onAccepted: v => { if (root.validTime(v.trim())) Prefs.nightFrom = v.trim(); }
    }
    TextFieldRow {
        last: true
        visible: Prefs.nightAuto
        icon: "wb_twilight"
        text: "To"
        subtext: "24-hour time, like 06:30"
        value: Prefs.nightTo
        placeholder: "06:30"
        onAccepted: v => { if (root.validTime(v.trim())) Prefs.nightTo = v.trim(); }
    }

    SectionHeader { text: "Breaks" }

    ToggleRow {
        first: true
        icon: "notifications_active"
        text: "Eye break reminders"
        subtext: "A notification every so often asks you to look at something far away (the 20-20-20 rule)"
        checked: Prefs.eyeBreak
        onToggled: v => Prefs.eyeBreak = v
    }
    StepperRow {
        icon: "timer"
        text: "Remind every"
        disabled: !Prefs.eyeBreak
        value: Prefs.eyeBreakMin
        from: 5
        to: 120
        stepSize: 5
        suffix: " min"
        onMoved: v => Prefs.eyeBreakMin = v
    }
    StepperRow {
        icon: "visibility_off"
        text: "Look away for"
        disabled: !Prefs.eyeBreak
        value: Prefs.eyeBreakLook
        from: 10
        to: 60
        stepSize: 5
        suffix: " s"
        onMoved: v => Prefs.eyeBreakLook = v
    }
    RowBase {
        last: true
        icon: "notification_add"
        text: "Remind me now"
        subtext: "Send one to see what it looks like"
        clickable: true
        onClicked: EyeCare.remind()
    }

    Body {
        Layout.fillWidth: true
        Layout.topMargin: 14
        Layout.leftMargin: 6
        wrapMode: Text.WordWrap
        font.pixelSize: 12
        color: Theme.m3onSurfaceVariant
        text: "From the terminal or key bindings: qs -c phoenix ipc call display night on | off | toggle, "
            + "display temperature 4000, display gamma 90, display profile day | comfort | reading | night. "
            + "Brightness keys: ipc call osd brightness up | down."
    }
}
