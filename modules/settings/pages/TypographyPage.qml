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
    title: "Typography"
    isSubPage: true

    function pick(target: string): void {
        SettingsState.pickTarget = target;
        SettingsState.push("FontPicker");
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.bottomMargin: 10
        implicitHeight: preview.implicitHeight + 48
        radius: Theme.r(28)
        color: Theme.surfaceContainerHigh

        ColumnLayout {
            id: preview
            anchors.fill: parent
            anchors.margins: 24
            spacing: 6

            Body {
                Layout.fillWidth: true
                text: "Phoenix"
                font.family: Theme.fontDisplay
                font.pixelSize: 44
                font.weight: Font.Bold
                color: Theme.primary
            }
            Body {
                Layout.fillWidth: true
                text: "Soft tonal colours, springy shapes"
                font.family: Theme.fontDisplay
                font.pixelSize: 22
                font.weight: Font.Medium
            }
            Body {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                elide: Text.ElideNone
                text: "The quick brown fox jumps over the lazy dog. 0123456789"
                color: Theme.m3onSurfaceVariant
            }
        }
    }

    SectionHeader { first: true; text: "Fonts" }

    NavRow {
        first: true
        icon: "title"
        text: "Display font"
        subtext: "Clock, headings, numbers"
        value: Prefs.fontDisplay
        onClicked: root.pick("fontDisplay")
    }
    NavRow {
        last: true
        icon: "text_fields"
        text: "Body font"
        subtext: "Labels and text"
        value: Prefs.fontBody
        onClicked: root.pick("fontBody")
    }

    RowBase {
        first: true
        last: true
        Layout.topMargin: 14
        clickable: true
        icon: "restart_alt"
        text: "Reset to defaults"
        subtext: "Rubik and Gabarito"
        onClicked: {
            Prefs.fontBody = "Rubik";
            Prefs.fontDisplay = "Gabarito";
        }
    }
}
