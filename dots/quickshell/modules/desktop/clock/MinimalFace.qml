import QtQuick
import QtQuick.Effects
import qs.services
import qs.theme

Item {
    id: root

    Text {
        anchors.fill: parent
        anchors.margins: Math.min(parent.width, parent.height) * 0.05
        text: WidgetClock.time
        font.family: Theme.fontDisplay
        font.pixelSize: height
        fontSizeMode: Text.Fit
        minimumPixelSize: 10
        font.weight: Font.Black
        color: Theme.m3onSurface
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter

        layer.enabled: width > 0 && height > 0
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowVerticalOffset: 1.5
            shadowBlur: 0.35
            shadowOpacity: 0.55
        }
    }
}
