import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme

SideDialog {
    id: root
    title: "Eye protection"

    function validTime(t: string): bool { return /^([01]?\d|2[0-3]):[0-5]\d$/.test(t); }

    SwitchRow {
        Layout.fillWidth: true
        label: "Enable now"
        checked: Night.active
        onToggled: value => Night.toggle(value)
    }
    SwitchRow {
        Layout.fillWidth: true
        label: "Automatic"
        hint: "Turn on between the times below"
        checked: Prefs.nightAuto
        onToggled: value => Prefs.nightAuto = value
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10
        visible: Prefs.nightAuto
        Repeater {
            model: [{ label: "From", key: "nightFrom" }, { label: "To", key: "nightTo" }]
            Rectangle {
                id: timeBox
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 52
                radius: Theme.r(16)
                color: Theme.surfaceContainerHighest
                border.width: field.activeFocus ? 2 : 0
                border.color: Theme.primary
                Column {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.topMargin: 6
                    SText { text: timeBox.modelData.label; font.pixelSize: 11; color: Theme.m3onSurfaceVariant }
                    TextInput {
                        id: field
                        width: parent.width - 14
                        text: Prefs[timeBox.modelData.key]
                        maximumLength: 5
                        validator: RegularExpressionValidator { regularExpression: /^[0-9:]*$/ }
                        font.family: Theme.fontBody
                        font.pixelSize: 16
                        color: Theme.m3onSurface
                        onEditingFinished: {
                            if (root.validTime(text)) Prefs[timeBox.modelData.key] = text;
                            else text = Prefs[timeBox.modelData.key];
                        }
                    }
                }
            }
        }
    }

    SText {
        text: "Intensity  " + Prefs.nightTemp + "K"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: Theme.m3onSurfaceVariant
    }
    Slider {
        Layout.fillWidth: true
        value: (6500 - Prefs.nightTemp) / 5300
        onMoved: v => Prefs.nightTemp = Math.round((6500 - v * 5300) / 100) * 100
    }

    SText {
        visible: Brightness.available
        text: "Brightness  " + Math.round(Brightness.value * 100) + "%"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: Theme.m3onSurfaceVariant
    }
    Slider {
        visible: Brightness.available
        Layout.fillWidth: true
        value: Brightness.value
        onMoved: v => Brightness.set(v)
    }

    SText {
        text: "Gamma  " + Math.round(Night.gamma) + "%"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: Theme.m3onSurfaceVariant
    }
    Slider {
        Layout.fillWidth: true
        from: Night.gammaLowerLimit
        to: 100
        value: Night.gamma
        onMoved: v => Night.setGamma(v)
    }
}
