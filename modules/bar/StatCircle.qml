import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs.components
import qs.config
import qs.theme

Item {
    id: root

    property real value: 0                       
    property string icon: "memory"
    property real warnAt: 85                     
    property color accent: Theme.primary         
    property color track: Qt.alpha(Theme.m3onSurfaceVariant, 0.2)    
    property color iconColor: Theme.m3onSurfaceVariant               
    property color numberColor: Theme.m3onSurface
    property bool showNumber: false
    readonly property int diameter: 28

    readonly property real fill: Math.max(0, Math.min(1, isNaN(value) ? 0 : value / 100))
    readonly property bool hot: value >= warnAt
    readonly property color liquid: hot ? Theme.error : accent
    readonly property color onLiquid: liquid.hslLightness > 0.55 ? Qt.rgba(0, 0, 0, 0.82) : Qt.rgba(1, 1, 1, 0.94)

    implicitWidth: ring.width + (showNumber ? 4 + numRow.implicitWidth : 0)
    implicitHeight: diameter

    property real animFill: fill
    Behavior on animFill { NumberAnimation { duration: 700; easing.type: Easing.OutQuint } }
    readonly property real waveAmp: (animFill > 0.02 && animFill < 0.98) ? 2.4 * Math.sin(animFill * Math.PI) : 0
    property real wavePhase: 0.8
    property bool settling: false
    property real lastValue: 0
    Component.onCompleted: lastValue = value
    onValueChanged: {
        if (Math.abs(value - lastValue) < 2) return;
        lastValue = value;
        settling = true;
        settle.restart();
    }
    Timer { id: settle; interval: 1600; onTriggered: root.settling = false }
    NumberAnimation {
        target: root
        property: "wavePhase"
        from: 0
        to: Math.PI * 2
        duration: 1300
        loops: Animation.Infinite
        running: root.visible && root.settling && root.animFill > 0.02 && root.animFill < 0.98
    }

    Rectangle {
        id: ring
        width: root.diameter
        height: root.diameter
        radius: width / 2
        color: root.track

        Item {
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: circleMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
            WaveFill {
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                rotation: -90
                fillLevel: root.animFill
                waveAmp: Math.min(root.waveAmp, Math.min(width * root.animFill, width * (1 - root.animFill)))
                phase: root.wavePhase
                color1: Qt.lighter(root.liquid, 1.2)
                color2: root.liquid
            }
        }
        Item {
            id: circleMask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "black"
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: root.icon
            size: 16
            fill: 1
            color: root.animFill > 0.5 ? root.onLiquid : root.iconColor
            Behavior on color { ColorAnimation { duration: 250 } }
        }
    }

    Row {
        id: numRow
        visible: root.showNumber
        anchors.left: ring.right
        anchors.leftMargin: 4
        anchors.verticalCenter: ring.verticalCenter
        TextMetrics {
            id: numW
            font.family: Theme.fontBody
            font.pixelSize: 13 * Prefs.barFontScale
            font.weight: Prefs.barFontWeight
            text: "100%"
        }
        Text {
            width: Math.ceil(numW.width)
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.value) + "%"
            font.family: Theme.fontBody
            font.pixelSize: 13 * Prefs.barFontScale
            font.weight: Prefs.barFontWeight
            color: root.hot ? Theme.error : root.numberColor
            Behavior on color { ColorAnimation { duration: 200 } }
        }
    }
}
