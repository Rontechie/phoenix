import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "phoenix-widgets"

        CalendarWidget {
            visible: Prefs.widgetCalendar
            x: 32
            y: 32
        }

        GlanceWidget { visible: Prefs.widgetGlance }

        DesktopClock {
            visible: Prefs.widgetClock
        }

        Column {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 32
            anchors.rightMargin: 32
            spacing: Theme.gap

            StatsWidget { visible: Prefs.widgetStats }
            MediaWidget { visible: Prefs.widgetMedia }
        }
    }
}
