pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    readonly property string font: Prefs.fontBody
    onFontChanged: sync()

    function sync() {
        if (!font) return;
        writer.running = false;
        writer.running = true;
    }

    Process {
        id: writer
        command: ["sh", "-c",
            "mkdir -p \"$1\" && printf '* {\\n    font: \"%s 12\";\\n}\\n' \"$2\" > \"$1/rofi-font.rasi\"",
            "sh", Prefs.stateDir, root.font]
    }

    Component.onCompleted: sync()
}
