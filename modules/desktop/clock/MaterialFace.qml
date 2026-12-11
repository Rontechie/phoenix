import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs.services
import qs.theme

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Math.min(parent.width, parent.height) * 0.03
        spacing: -Math.min(parent.width, parent.height) * 0.05

        Text {
            Layout.fillWidth: true
            Layout.fillHeight: true
            text: WidgetClock.hours
            font.family: Theme.fontDisplay
            font.pixelSize: 600
            fontSizeMode: Text.Fit
            minimumPixelSize: 10
            font.weight: Font.Black
            color: Theme.m3onSurface
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            Layout.fillWidth: true
            Layout.fillHeight: true
            text: WidgetClock.minutes
            font.family: Theme.fontDisplay
            font.pixelSize: 600
            fontSizeMode: Text.Fit
            minimumPixelSize: 10
            font.weight: Font.Black
            color: Theme.primary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        layer.enabled: width > 0 && height > 0
        layer.smooth: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowVerticalOffset: 3
            shadowBlur: 0.55
            shadowOpacity: 0.5
        }
    }
}
