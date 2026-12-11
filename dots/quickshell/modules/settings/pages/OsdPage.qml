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
    title: "On-screen display"
    isSubPage: true

    ToggleRow {
        first: true
        icon: "pip"
        text: "Show the notch"
        subtext: "Shows up when volume, brightness, the mic or the lock keys change, then closes"
        checked: Prefs.osdEnabled
        onToggled: v => Prefs.osdEnabled = v
    }
    ToggleRow {
        icon: "volume_up"
        text: "Volume and mute"
        disabled: !Prefs.osdEnabled
        checked: Prefs.osdVolume
        onToggled: v => Prefs.osdVolume = v
    }
    ToggleRow {
        icon: "mic"
        text: "Microphone"
        disabled: !Prefs.osdEnabled
        checked: Prefs.osdMic
        onToggled: v => Prefs.osdMic = v
    }
    ToggleRow {
        icon: "brightness_medium"
        text: "Brightness"
        subtext: Brightness.available ? "Also shows changes made by brightness keys" : "No backlight found on this machine"
        disabled: !Prefs.osdEnabled || !Brightness.available
        checked: Prefs.osdBrightness
        onToggled: v => Prefs.osdBrightness = v
    }
    ToggleRow {
        icon: "keyboard_capslock"
        text: "Caps lock and num lock"
        subtext: "Read from the keyboard's lights"
        disabled: !Prefs.osdEnabled
        checked: Prefs.osdLocks
        onToggled: v => Prefs.osdLocks = v
    }
    ToggleRow {
        last: true
        icon: "keyboard"
        text: "Keyboard layout"
        subtext: "When the layout switches (needs Hyprland)"
        disabled: !Prefs.osdEnabled
        checked: Prefs.osdLayout
        onToggled: v => Prefs.osdLayout = v
    }

    SectionHeader { text: "Look" }

    ToggleRow {
        first: true
        icon: "pip"
        text: "Attach to the bar"
        subtext: "Grow out of the bar's edge as a notch with curved corners. Off gives a free pill you can place anywhere"
        disabled: !Prefs.osdEnabled
        checked: Prefs.osdAttach
        onToggled: v => Prefs.osdAttach = v
    }
    ToggleRow {
        icon: "percent"
        text: "Show the percentage"
        disabled: !Prefs.osdEnabled
        checked: Prefs.osdShowPercent
        onToggled: v => Prefs.osdShowPercent = v
    }
    StepperRow {
        icon: "swap_horiz"
        text: "Position across"
        subtext: "Free pill only: 0 is the left edge, 100 the right"
        disabled: !Prefs.osdEnabled
        value: Prefs.osdHorizontal
        from: 0
        to: 100
        stepSize: 5
        suffix: " %"
        onMoved: v => Prefs.osdHorizontal = v
    }
    StepperRow {
        icon: "swap_vert"
        text: "Position down"
        subtext: "Free pill only: 0 is the top edge, 100 the bottom"
        disabled: !Prefs.osdEnabled
        value: Prefs.osdVertical
        from: 0
        to: 100
        stepSize: 5
        suffix: " %"
        onMoved: v => Prefs.osdVertical = v
    }
    StepperRow {
        last: true
        icon: "timer"
        text: "Stay down for"
        subtext: "How long it stays before closing. Resting the pointer on it keeps it open"
        disabled: !Prefs.osdEnabled
        value: Prefs.osdTimeout
        from: 600
        to: 5000
        stepSize: 200
        suffix: " ms"
        onMoved: v => Prefs.osdTimeout = v
    }

    Body {
        Layout.fillWidth: true
        Layout.topMargin: 14
        Layout.leftMargin: 6
        wrapMode: Text.WordWrap
        font.pixelSize: 12
        color: Theme.m3onSurfaceVariant
        text: "Click the icon to mute and drag the bar to change the level. With the bar at the bottom it opens from the bottom edge. "
            + "To drive it from key bindings: qs -c phoenix ipc call osd volume up | down | mute, "
            + "osd mic up | down | mute and osd brightness up | down."
    }
}
