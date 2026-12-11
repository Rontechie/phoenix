pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.components
import qs.config
import qs.modules.dashboard
import qs.services
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property bool focusedHere: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name === modelData.name : true
        readonly property bool open: OsdState.shown && focusedHere
        readonly property bool atBottom: Config.barAtBottom

        readonly property bool attached: Prefs.osdAttach
        readonly property bool hasBar: Prefs.barAllMonitors || modelData === Quickshell.screens[0]
        readonly property real edge: hasBar ? Math.max(0, BarPrefs.barEdge) : 0

        readonly property real bodyH: 58
        readonly property real bodyW: 296
        readonly property real collapsedW: 58
        readonly property real flare: Theme.r(16)

        property bool ready: false
        Component.onCompleted: Qt.callLater(() => win.ready = true)
        property real p: (ready && open) ? 1 : 0
        Behavior on p {
            NumberAnimation {
                duration: win.open ? 450 : 300
                easing.type: win.open ? Easing.OutQuint : Easing.InCubic
            }
        }
        visible: open || p > 0.001

        readonly property bool want: open && (hover.hovered || levelSlider.dragging)
        onWantChanged: OsdState.hold = want

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "phoenix-osd"
        mask: Region { item: win.visible ? box : null }

        readonly property color fill: BarPrefs.style === "hug" ? BarPrefs.frameColor
            : BarPrefs.style === "solid" ? Config.fade(Theme.surfaceContainer, Prefs.barOpacity)
            : Config.fade(Theme.tileHigh, Prefs.barOpacity)
        readonly property color accent: {
            switch (OsdState.kind) {
            case "brightness":
            case "mic": return Theme.tertiary;
            }
            return Theme.primary;
        }
        readonly property color ink: OsdState.isMuted ? Theme.m3onSurfaceVariant : accent

        Item {
            id: box

            width: win.attached ? win.bodyW + win.flare * 2 : win.collapsedW + (win.bodyW - win.collapsedW) * win.p
            height: win.attached ? win.bodyH * win.p : win.bodyH
            x: win.attached ? (win.width - width) / 2 : (win.width - width) * Prefs.osdHorizontal / 100
            y: win.attached ? (win.atBottom ? win.height - win.edge - height : win.edge)
                            : (win.height - height) * Prefs.osdVertical / 100
            opacity: win.attached ? 1 : Math.max(0, Math.min(1, win.p * 1.5))

            HoverHandler { id: hover }

            NotchShape {
                visible: win.attached
                anchors.fill: parent
                fillColor: win.fill
                flare: win.flare
                radius: Theme.r(24)
                transform: Scale {
                    origin.y: box.height / 2
                    yScale: win.atBottom ? -1 : 1
                }
            }
            Rectangle {
                visible: !win.attached
                anchors.fill: parent
                radius: Theme.r(20)
                color: win.fill
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, 0.45)
            }

            Item {
                anchors.fill: parent
                clip: true

                Item {
                    id: content
                    x: win.attached ? win.flare : 0
                    width: win.bodyW
                    height: win.bodyH
                    y: win.atBottom && win.attached ? parent.height - height : 0
                    opacity: Math.max(0, Math.min(1, (win.p - 0.2) / 0.8))

                    Item {
                        id: iconCell
                        width: 58
                        height: parent.height
                        Rectangle {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            radius: 8
                            color: iconMouse.containsMouse ? Qt.alpha(Theme.m3onSurface, 0.12) : "transparent"
                        }
                        MaterialIcon {
                            anchors.centerIn: parent
                            text: OsdState.icon
                            size: 20
                            fill: 1
                            color: OsdState.isToggle ? (OsdState.on ? win.accent : Theme.m3onSurfaceVariant) : win.ink
                        }
                        MouseArea {
                            id: iconMouse
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            hoverEnabled: true
                            enabled: OsdState.kind === "volume" || OsdState.kind === "mic"
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: OsdState.toggleMute()
                        }
                    }

                    Item {
                        id: levelSlider
                        visible: !OsdState.isToggle
                        x: 58
                        width: parent.width - 116
                        height: 44
                        anchors.verticalCenter: parent.verticalCenter
                        readonly property bool dragging: sliderMouse.pressed
                        readonly property real v: Math.max(0, Math.min(1, OsdState.value))
                        readonly property real trackH: 30
                        readonly property real gap: 6
                        property real hx: 2 + v * (width - 4)
                        readonly property real handleW: sliderMouse.pressed ? 2 : 4
                        readonly property real activeW: Math.max(0, hx - 2 - gap)
                        readonly property real restX: hx + 2 + gap
                        readonly property real restW: Math.max(0, width - restX)

                        Behavior on hx {
                            enabled: !sliderMouse.pressed
                            NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                        }

                        Rectangle {
                            visible: levelSlider.activeW > 0.5
                            anchors.verticalCenter: parent.verticalCenter
                            x: 0
                            width: levelSlider.activeW
                            height: levelSlider.trackH
                            topLeftRadius: 12
                            bottomLeftRadius: 12
                            topRightRadius: 3
                            bottomRightRadius: 3
                            color: win.ink
                        }
                        Rectangle {
                            visible: levelSlider.restW > 0.5
                            anchors.verticalCenter: parent.verticalCenter
                            x: levelSlider.restX
                            width: levelSlider.restW
                            height: levelSlider.trackH
                            topLeftRadius: 3
                            bottomLeftRadius: 3
                            topRightRadius: 12
                            bottomRightRadius: 12
                            color: Qt.alpha(Theme.m3onSurface, 0.16)
                            Rectangle {
                                visible: parent.width > 24
                                anchors.verticalCenter: parent.verticalCenter
                                x: parent.width - 12
                                width: 4
                                height: 4
                                radius: 2
                                color: win.ink
                            }
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: levelSlider.hx - width / 2
                            width: levelSlider.handleW
                            height: 42
                            radius: width / 2
                            color: win.ink
                            Behavior on width { NumberAnimation { duration: 100 } }
                        }
                        MouseArea {
                            id: sliderMouse
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onPressed: mouse => OsdState.setValue((mouse.x - 2) / (width - 4))
                            onPositionChanged: mouse => { if (pressed) OsdState.setValue((mouse.x - 2) / (width - 4)); }
                        }
                    }
                    Item {
                        visible: !OsdState.isToggle && Prefs.osdShowPercent
                        x: parent.width - 58
                        width: 58
                        height: parent.height
                        Text {
                            anchors.centerIn: parent
                            text: Math.round(levelSlider.v * 100).toString()
                            font.family: Theme.fontBody
                            font.pixelSize: 13
                            font.bold: true
                            color: OsdState.isMuted ? Theme.m3onSurfaceVariant : Theme.m3onSurface
                        }
                    }

                    RowLayout {
                        visible: OsdState.isToggle
                        x: 58
                        width: parent.width - 58 - 16
                        height: parent.height
                        spacing: 8
                        Text {
                            Layout.fillWidth: true
                            text: OsdState.title
                            elide: Text.ElideRight
                            font.family: Theme.fontBody
                            font.pixelSize: 14
                            font.bold: true
                            color: Theme.m3onSurface
                        }
                        Rectangle {
                            Layout.alignment: Qt.AlignVCenter
                            implicitWidth: statusText.implicitWidth + 20
                            implicitHeight: 24
                            radius: 6
                            color: OsdState.on ? win.accent : Qt.alpha(Theme.m3onSurface, 0.12)
                            Text {
                                id: statusText
                                anchors.centerIn: parent
                                text: OsdState.status
                                font.family: Theme.fontBody
                                font.pixelSize: 11
                                font.bold: true
                                color: OsdState.on ? Theme.m3onPrimary : Theme.m3onSurfaceVariant
                            }
                        }
                    }
                }
            }
        }
    }
}
