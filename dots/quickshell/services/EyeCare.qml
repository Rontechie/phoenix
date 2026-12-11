pragma Singleton
import QtQuick
import Quickshell
import qs.config

Singleton {
    id: root

    function remind(): void {
        Quickshell.execDetached(["notify-send", "-a", "Phoenix", "-i", "view-reveal-symbolic", "-t", "10000",
            "Eye break", "Look at something far away for " + Prefs.eyeBreakLook + " seconds."]);
    }

    function init(): void {}

    Timer {
        interval: Math.max(1, Prefs.eyeBreakMin) * 60000
        repeat: true
        running: Prefs.eyeBreak
        onTriggered: root.remind()
    }
}
