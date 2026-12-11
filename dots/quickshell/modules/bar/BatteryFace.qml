import QtQuick
import QtQuick.Effects
import qs.components
import qs.config
import qs.theme

Item {
    id: root

    property string style: "classic"        
    property real level: 0                  
    property bool charging: false           
    property bool activelyCharging: false   
    property bool showPercent: true
    property bool showIcon: true
    property real rTL: -1
    property real rTR: -1
    property real rBL: -1
    property real rBR: -1

    readonly property int pillH: 36
    readonly property real k: Prefs.barFontScale
    readonly property real fill: Math.max(0, Math.min(1, isNaN(level) ? 0 : level))
    readonly property int pct: Math.round(fill * 100)
    readonly property bool low: !charging && pct <= 15
    readonly property bool warn: !charging && pct > 15 && pct <= 25
    readonly property bool isPill: style === "classic" || style === "minimal"

    readonly property color accent: charging ? "#86d99b" : (low ? Theme.error : (warn ? "#f4b27c" : Theme.primary))
    readonly property color inkOnFill: Qt.rgba(0, 0, 0, 0.82)

    readonly property string iconName: {
        if (style === "minimal" && charging) return "bolt";
        if (charging) return "battery_charging_full";
        if (pct > 85) return "battery_full";
        if (pct > 55) return "battery_5_bar";
        if (pct > 30) return "battery_3_bar";
        if (pct > 12) return "battery_1_bar";
        return "battery_alert";
    }

    property real animFill: fill
    Behavior on animFill { NumberAnimation { duration: 600; easing.type: Easing.OutQuint } }
    property real wavePhase: 0.8
    property bool settling: false
    readonly property real maxAmp: charging ? 4.5 : 2.5
    readonly property real waveAmp: (animFill < 0.99 && animFill > 0.01) ? maxAmp * Math.sin(animFill * Math.PI) : 0

    onFillChanged: { settling = true; settle.restart(); }
    onChargingChanged: { settling = true; settle.restart(); }
    Timer { id: settle; interval: 1800; onTriggered: root.settling = false }
    NumberAnimation {
        target: root
        property: "wavePhase"
        from: 0
        to: Math.PI * 2
        duration: root.charging ? 1200 : 2200
        loops: Animation.Infinite
        running: root.visible && root.isPill && root.animFill > 0 && root.animFill < 1
                 && (root.activelyCharging || root.settling)
    }

    implicitWidth: isPill ? pill.width + (style === "minimal" ? cap.width : 0) : plain.implicitWidth
    implicitHeight: pillH

    Row {
        visible: root.isPill
        spacing: 0
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            id: pill
            height: root.pillH
            width: Math.max(root.pillH * 1.3, content.implicitWidth + 22 * root.k)
            Behavior on width { NumberAnimation { duration: 480; easing.type: Easing.OutQuint } }
            readonly property real full: height / 2
            topLeftRadius: root.rTL >= 0 ? Math.min(root.rTL, full) : full
            topRightRadius: root.rTR >= 0 ? Math.min(root.rTR, full) : full
            bottomLeftRadius: root.rBL >= 0 ? Math.min(root.rBL, full) : full
            bottomRightRadius: root.rBR >= 0 ? Math.min(root.rBR, full) : full
            scale: mouse.pressed ? 0.94 : (mouse.containsMouse ? 1.04 : 1)
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            color: Theme.surfaceContainerHigh

            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: roundMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
                WaveFill {
                    anchors.fill: parent
                    fillLevel: root.animFill
                    waveAmp: Math.min(root.waveAmp, Math.min(width * root.animFill, width * (1 - root.animFill)))
                    phase: root.wavePhase
                    color1: root.style === "minimal" ? root.accent : Qt.lighter(root.accent, 1.2)
                    color2: root.accent
                    opacity: mouse.containsMouse ? 1 : 0.94
                }
            }
            Item {
                id: roundMask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                Rectangle {
                    anchors.fill: parent
                    topLeftRadius: pill.topLeftRadius
                    topRightRadius: pill.topRightRadius
                    bottomLeftRadius: pill.bottomLeftRadius
                    bottomRightRadius: pill.bottomRightRadius
                    color: "black"
                }
            }

            Row {
                id: content
                anchors.centerIn: parent
                spacing: 6 * root.k
                MaterialIcon {
                    visible: root.showIcon
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.iconName
                    size: 18 * root.k
                    fill: 1
                    color: Theme.m3onSurfaceVariant
                }
                Text {
                    visible: root.showPercent
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.pct + "%"
                    font.family: Theme.fontBody
                    font.pixelSize: 12.6 * root.k
                    font.bold: true
                    color: Theme.m3onSurface
                }
            }

            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: liquidMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
                Row {
                    x: content.x
                    y: content.y
                    spacing: content.spacing
                    MaterialIcon {
                        visible: root.showIcon
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.iconName
                        size: 18 * root.k
                        fill: 1
                        color: root.inkOnFill
                    }
                    Text {
                        visible: root.showPercent
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.pct + "%"
                        font.family: Theme.fontBody
                        font.pixelSize: 12.6 * root.k
                        font.bold: true
                        color: root.inkOnFill
                    }
                }
            }
            Item {
                id: liquidMask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                WaveFill {
                    anchors.fill: parent
                    fillLevel: root.animFill
                    waveAmp: Math.min(root.waveAmp, Math.min(width * root.animFill, width * (1 - root.animFill)))
                    phase: root.wavePhase
                    color1: "black"
                    color2: "black"
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                hoverEnabled: true
            }
        }

        Item {
            id: cap
            visible: root.style === "minimal"
            width: visible ? 5 * root.k : 0
            height: root.pillH
            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 4 * root.k
                height: Math.round(root.pillH * 0.38)
                radius: 1.5
                color: Theme.outlineVariant
            }
        }
    }

    Rectangle {
        id: plain
        visible: !root.isPill
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: plainRow.implicitWidth + (root.style === "button" ? 24 * root.k : 0)
        width: implicitWidth
        height: root.style === "button" ? root.pillH : plainRow.implicitHeight
        topLeftRadius: root.rTL >= 0 ? Math.min(root.rTL, height / 2) : height / 2
        topRightRadius: root.rTR >= 0 ? Math.min(root.rTR, height / 2) : height / 2
        bottomLeftRadius: root.rBL >= 0 ? Math.min(root.rBL, height / 2) : height / 2
        bottomRightRadius: root.rBR >= 0 ? Math.min(root.rBR, height / 2) : height / 2
        color: root.style === "button" ? Qt.lighter(Theme.surfaceContainerHigh, 1.1) : "transparent"
        scale: btnMouse.pressed ? 0.94 : 1
        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Row {
            id: plainRow
            anchors.centerIn: parent
            spacing: 6 * root.k
            MaterialIcon {
                visible: root.showIcon
                anchors.verticalCenter: parent.verticalCenter
                text: root.iconName
                size: 18 * root.k
                fill: 1
                color: root.accent
            }
            Text {
                visible: root.showPercent
                anchors.verticalCenter: parent.verticalCenter
                text: root.pct + "%"
                font.family: Theme.fontBody
                font.pixelSize: 12.6 * root.k
                font.bold: true
                color: root.style === "button" ? root.accent : Theme.m3onSurface
            }
        }
        MouseArea {
            id: btnMouse
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            hoverEnabled: true
        }
    }
}
