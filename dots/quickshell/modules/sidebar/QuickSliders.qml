import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    implicitHeight: col.implicitHeight + 8
    radius: Theme.radiusMd
    color: Theme.surfaceContainerHighest

    readonly property real gammaZone: 0.3

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 0

        QuickSlider {
            visible: Brightness.available
            materialSymbol: "light_mode"
            secondaryMaterialSymbol: "wb_twilight"
            stopIndicatorValues: Night.gamma !== 100 && Brightness.value !== 0
                ? [root.gammaZone + Brightness.value * (1 - root.gammaZone)] : []
            value: Night.gamma >= 100
                ? root.gammaZone + Brightness.value * (1 - root.gammaZone)
                : (Night.gamma - Night.gammaLowerLimit) / (100 - Night.gammaLowerLimit) * root.gammaZone
            tooltipContent: Night.gamma >= 100 ? `${Math.round(Brightness.value * 100)}%` : `Gamma ${Math.round(Night.gamma)}%`
            onMoved: {
                if (value >= root.gammaZone) {
                    Brightness.set((value - root.gammaZone) / (1 - root.gammaZone));
                    if (Night.gamma !== 100) Night.setGamma(100);
                } else {
                    if (Brightness.value !== 0) Brightness.set(0);
                    Night.setGamma(value / root.gammaZone * (100 - Night.gammaLowerLimit) + Night.gammaLowerLimit);
                }
            }
        }

        QuickSlider {
            materialSymbol: Audio.volumeIcon(Audio.sink && Audio.sink.audio ? Audio.sink.audio.volume : 0,
                                             Audio.sink && Audio.sink.audio ? Audio.sink.audio.muted : false)
            value: Audio.sink && Audio.sink.audio ? Audio.sink.audio.volume : 0
            onMoved: Audio.setVolume(Audio.sink, value)
        }

        QuickSlider {
            materialSymbol: Audio.source && Audio.source.audio && Audio.source.audio.muted ? "mic_off" : "mic"
            value: Audio.source && Audio.source.audio ? Audio.source.audio.volume : 0
            onMoved: Audio.setVolume(Audio.source, value)
        }
    }

    component QuickSlider: StyledSlider {
        id: quickSlider
        required property string materialSymbol
        property string secondaryMaterialSymbol: ""
        Layout.fillWidth: true
        configuration: StyledSlider.Configuration.M
        stopIndicatorValues: []
        dividerValues: secondaryMaterialSymbol.length > 0 ? [secondaryIcon.iconLocation] : []

        MaterialIcon {
            id: icon
            property bool nearFull: quickSlider.value >= 0.9
            anchors {
                verticalCenter: quickSlider.verticalCenter
                right: nearFull ? quickSlider.handle.right : quickSlider.right
                rightMargin: nearFull ? 14 : 8
            }
            size: 20
            color: nearFull ? Theme.m3onPrimary : Theme.m3onSecondaryContainer
            text: quickSlider.materialSymbol

            Behavior on color {
                ColorAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects }
            }
            Behavior on anchors.rightMargin {
                NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects }
            }
        }

        MaterialIcon {
            id: secondaryIcon
            visible: quickSlider.secondaryMaterialSymbol.length > 0
            property real iconLocation: 0.3
            property bool nearIcon: iconLocation - quickSlider.value <= 0.1
                && iconLocation - quickSlider.value > (quickSlider.handleWidth + 8 - 14) / quickSlider.effectiveDraggingWidth
            anchors {
                verticalCenter: quickSlider.verticalCenter
                right: nearIcon ? quickSlider.handle.right : quickSlider.right
                rightMargin: nearIcon ? 14 : (1 - iconLocation) * quickSlider.effectiveDraggingWidth + quickSlider.rightPadding + 8
            }
            size: 20
            color: quickSlider.value >= iconLocation - 0.1 ? Theme.m3onPrimary : Theme.m3onSecondaryContainer
            text: quickSlider.secondaryMaterialSymbol

            Behavior on color {
                ColorAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects }
            }
        }
    }
}
