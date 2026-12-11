import QtQuick
import QtQuick.Effects
import qs.services
import qs.theme

Item {
    id: root

    Text {
        anchors.fill: parent
        anchors.margins: Math.min(parent.width, parent.height) * 0.06
        text: WidgetClock.hours + ":" + WidgetClock.minutes
        font.family: Theme.fontDisplay
        font.pixelSize: height
        fontSizeMode: Text.Fit
        minimumPixelSize: 12
        font.weight: Font.Black
        font.letterSpacing: height * 0.01
        color: Qt.tint(Theme.m3onSurface, Qt.alpha(Theme.primary, 0.14))
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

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
