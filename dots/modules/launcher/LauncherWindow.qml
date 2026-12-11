pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.components
import qs.config
import qs.services
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property bool focusedHere: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name === modelData.name : true
        readonly property bool open: Launcher.open && focusedHere

        visible: open || panel.opacity > 0.01
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "phoenix-launcher"
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onOpenChanged: {
            if (open) {
                list.currentIndex = 0;
                search.text = "";
                Qt.callLater(() => search.forceActiveFocus());
            }
        }

        readonly property int rowH: 54
        readonly property int rows: Math.max(4, Math.min(10, Prefs.launcherRows))
        readonly property int headerH: Prefs.launcherBanner ? 196 : 112
        readonly property int shown: Math.max(1, Math.min(rows, Launcher.results.length))
        readonly property color bannerText: "#f4f4f4"
        readonly property color scrim: Qt.rgba(0, 0, 0, Prefs.launcherBanner ? 0.46 : 0)

        readonly property var modeInfo: ({
            apps: { icon: "apps", label: "Apps", hint: "Search apps" },
            run: { icon: "terminal", label: "Run", hint: "Type a command to run" },
            windows: { icon: "web_asset", label: "Windows", hint: "Search open windows" }
        })

        Item {
            anchors.fill: parent

            MouseArea {
                anchors.fill: parent
                onClicked: Launcher.hide()
            }

            Rectangle {
                id: panel
                width: Math.min(parent.width - 48, 720)
                height: win.headerH + listWrap.height + footer.height
                x: (parent.width - width) / 2
                y: Math.max(40, parent.height * 0.14)
                radius: Theme.radiusLg
                color: Theme.surfaceContainerLow
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, 0.5)

                opacity: win.open ? 1 : 0
                scale: win.open ? 1 : 0.94
                transformOrigin: Item.Top
                Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                Behavior on scale {
                    NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                }
                Behavior on height {
                    NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                }

                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: Qt.rgba(0, 0, 0, 0.55)
                    shadowBlur: 1.0
                    shadowVerticalOffset: 10
                }

                MouseArea { anchors.fill: parent }   

                Item {
                    id: header
                    width: parent.width
                    height: win.headerH

                    Item {
                        id: banner
                        anchors.fill: parent
                        visible: Prefs.launcherBanner
                        layer.enabled: Prefs.launcherBanner
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: bannerMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1.0
                        }

                        Rectangle { anchors.fill: parent; color: Theme.surfaceContainerHigh }
                        Image {
                            anchors.fill: parent
                            source: Wallpapers.path ? Wallpapers.toUrl(Wallpapers.path) : ""
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 1400
                            asynchronous: true
                            cache: true
                            opacity: status === Image.Ready ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
                        }
                        Rectangle {
                            anchors.fill: parent
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.05) }
                                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.45) }
                            }
                        }
                    }
                    Item {
                        id: bannerMask
                        anchors.fill: parent
                        visible: false
                        layer.enabled: true
                        Rectangle {
                            anchors.fill: parent
                            topLeftRadius: panel.radius
                            topRightRadius: panel.radius
                            color: "black"
                        }
                    }

                    component RoundBtn: Item {
                        id: btn
                        property string symbol: ""
                        property bool selected: false
                        property color baseColor: "transparent"     
                        property color fgColor: "white"             
                        signal clicked()
                        implicitWidth: 46
                        implicitHeight: 46

                        Rectangle {
                            anchors.fill: parent
                            radius: mouse.pressed ? Theme.r(10) : (btn.selected ? Theme.r(16) : Theme.pill(height))
                            scale: mouse.pressed ? 0.92 : 1
                            color: btn.selected ? Theme.primary : btn.baseColor
                            Behavior on radius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
                            Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
                            Behavior on color { ColorAnimation { duration: Theme.durFast } }

                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: mouse.containsMouse && !btn.selected ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
                            }
                            MaterialIcon {
                                anchors.centerIn: parent
                                text: btn.symbol
                                size: 22
                                fill: btn.selected ? 1 : 0
                                color: btn.selected ? Theme.m3onPrimary : btn.fgColor
                            }
                        }
                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: btn.clicked()
                        }
                    }

                    RowLayout {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 22
                        anchors.bottomMargin: Prefs.launcherBanner ? 26 : 22
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 46
                            Layout.preferredHeight: 46
                            radius: Theme.pill(height)
                            color: Prefs.launcherBanner ? win.scrim : Theme.surfaceContainerHighest
                            MaterialIcon {
                                anchors.centerIn: parent
                                text: Launcher.mode === "apps" ? "search" : win.modeInfo[Launcher.mode].icon
                                size: 22
                                color: Prefs.launcherBanner ? win.bannerText : Theme.m3onSurface
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: Theme.pill(height)
                            color: Prefs.launcherBanner ? win.scrim : Theme.surfaceContainerHighest
                            border.width: search.activeFocus ? 2 : 0
                            border.color: Theme.primary
                            Behavior on border.width { NumberAnimation { duration: Theme.durFast } }

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 20
                                anchors.verticalCenter: parent.verticalCenter
                                visible: search.text === ""
                                text: win.modeInfo[Launcher.mode].hint
                                font.family: Theme.fontBody
                                font.pixelSize: 15
                                color: Prefs.launcherBanner ? Qt.rgba(1, 1, 1, 0.7) : Theme.m3onSurfaceVariant
                            }
                            TextInput {
                                id: search
                                anchors.fill: parent
                                anchors.leftMargin: 20
                                anchors.rightMargin: 20
                                verticalAlignment: TextInput.AlignVCenter
                                clip: true
                                font.family: Theme.fontBody
                                font.pixelSize: 15
                                color: Prefs.launcherBanner ? win.bannerText : Theme.m3onSurface
                                selectionColor: Theme.primary
                                selectedTextColor: Theme.m3onPrimary
                                onTextChanged: {
                                    Launcher.query = text;
                                    list.currentIndex = 0;
                                }

                                Keys.onPressed: event => {
                                    const ctrl = event.modifiers & Qt.ControlModifier;
                                    if (event.key === Qt.Key_Escape) {
                                        Launcher.hide();
                                    } else if (event.key === Qt.Key_Down || (ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N))) {
                                        list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1);
                                    } else if (event.key === Qt.Key_Up || (ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P))) {
                                        list.currentIndex = Math.max(0, list.currentIndex - 1);
                                    } else if (event.key === Qt.Key_PageDown) {
                                        list.currentIndex = Math.min(list.count - 1, list.currentIndex + win.rows);
                                    } else if (event.key === Qt.Key_PageUp) {
                                        list.currentIndex = Math.max(0, list.currentIndex - win.rows);
                                    } else if (event.key === Qt.Key_Tab) {
                                        Launcher.cycle(1);
                                        list.currentIndex = 0;
                                    } else if (event.key === Qt.Key_Backtab) {
                                        Launcher.cycle(-1);
                                        list.currentIndex = 0;
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        Launcher.activate(Launcher.results[list.currentIndex], !!(event.modifiers & Qt.ShiftModifier));
                                    } else {
                                        return;
                                    }
                                    event.accepted = true;
                                }
                            }
                        }

                        RoundBtn {
                            symbol: Wallpapers.dark ? "dark_mode" : "light_mode"
                            selected: false
                            baseColor: Prefs.launcherBanner ? win.scrim : Theme.surfaceContainerHighest
                            fgColor: Prefs.launcherBanner ? win.bannerText : Theme.m3onSurface
                            onClicked: Wallpapers.setDark(!Wallpapers.dark)
                        }
                        Repeater {
                            model: Launcher.modes
                            RoundBtn {
                                required property string modelData
                                symbol: win.modeInfo[modelData].icon
                                selected: Launcher.mode === modelData
                                baseColor: Prefs.launcherBanner ? win.scrim : Theme.surfaceContainerHighest
                                fgColor: Prefs.launcherBanner ? win.bannerText : Theme.m3onSurface
                                onClicked: {
                                    Launcher.setMode(modelData);
                                    list.currentIndex = 0;
                                    search.forceActiveFocus();
                                }
                            }
                        }
                    }
                }

                Item {
                    id: listWrap
                    anchors.top: header.bottom
                    width: parent.width
                    height: Math.max(win.shown, Launcher.results.length === 0 ? 3 : 0) * win.rowH + 20

                    Behavior on height {
                        NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                    }

                    ListView {
                        id: list
                        anchors.fill: parent
                        anchors.margins: 10
                        clip: true
                        model: Launcher.results
                        spacing: 0
                        currentIndex: 0
                        boundsBehavior: Flickable.StopAtBounds
                        highlightFollowsCurrentItem: false
                        highlightMoveDuration: 0
                        onCountChanged: if (currentIndex >= count) currentIndex = Math.max(0, count - 1)

                        highlight: Rectangle {
                            width: list.width
                            height: win.rowH
                            y: list.currentItem ? list.currentItem.y : 0
                            radius: Theme.pill(height) * 0.62
                            color: Theme.primary
                            visible: list.count > 0
                            Behavior on y {
                                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                            }
                        }

                        delegate: Item {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool current: ListView.isCurrentItem
                            width: list.width
                            height: win.rowH

                            readonly property color fg: current ? Theme.m3onPrimary : Theme.m3onSurface
                            readonly property color fgSub: current ? Qt.alpha(Theme.m3onPrimary, 0.72) : Theme.m3onSurfaceVariant

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 16
                                spacing: 14

                                Item {
                                    Layout.preferredWidth: 34
                                    Layout.preferredHeight: 34

                                    Image {
                                        anchors.fill: parent
                                        visible: !row.modelData.symbol
                                        source: row.modelData.symbol ? "" : Quickshell.iconPath(row.modelData.icon || "", "application-x-executable")
                                        sourceSize: Qt.size(68, 68)
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                    }
                                    Rectangle {
                                        anchors.fill: parent
                                        visible: !!row.modelData.symbol
                                        radius: Theme.r(12)
                                        color: row.current ? Qt.alpha(Theme.m3onPrimary, 0.14) : Theme.secondaryContainer
                                        MaterialIcon {
                                            anchors.centerIn: parent
                                            text: row.modelData.symbol || ""
                                            size: 20
                                            color: row.current ? Theme.m3onPrimary : Theme.m3onSecondaryContainer
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    Text {
                                        Layout.fillWidth: true
                                        text: row.modelData.name
                                        elide: Text.ElideRight
                                        font.family: Theme.fontBody
                                        font.pixelSize: 15
                                        font.weight: row.current ? Font.Medium : Font.Normal
                                        color: row.fg
                                        Behavior on color { ColorAnimation { duration: Theme.durFast } }
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        visible: text !== ""
                                        text: row.modelData.sub || ""
                                        elide: Text.ElideRight
                                        font.family: Theme.fontBody
                                        font.pixelSize: 12
                                        color: row.fgSub
                                        Behavior on color { ColorAnimation { duration: Theme.durFast } }
                                    }
                                }

                                MaterialIcon {
                                    visible: row.current
                                    text: "keyboard_return"
                                    size: 18
                                    color: Theme.m3onPrimary
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onPositionChanged: list.currentIndex = row.index
                                onClicked: Launcher.activate(row.modelData, false)
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        visible: Launcher.results.length === 0
                        spacing: 6
                        MaterialIcon {
                            Layout.alignment: Qt.AlignHCenter
                            text: Launcher.mode === "run" ? "terminal" : (search.text === "" ? "inbox" : "search_off")
                            size: 34
                            color: Theme.m3onSurfaceVariant
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: Launcher.mode === "run" ? "Type a command and press Enter"
                                : (search.text === "" ? "Nothing here" : "No matches for \"" + search.text + "\"")
                            font.family: Theme.fontBody
                            font.pixelSize: 14
                            color: Theme.m3onSurfaceVariant
                        }
                    }
                }

                Rectangle {
                    id: footer
                    anchors.top: listWrap.bottom
                    width: parent.width
                    height: 40
                    color: "transparent"

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        height: 1
                        color: Qt.alpha(Theme.outlineVariant, 0.5)
                    }

                    component Key: Row {
                        property string keys: ""
                        property string label: ""
                        spacing: 6
                        Rectangle {
                            height: 20
                            width: kt.implicitWidth + 12
                            radius: Theme.r(6)
                            color: Theme.surfaceContainerHighest
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                id: kt
                                anchors.centerIn: parent
                                text: parent.parent.keys
                                font.family: Theme.fontBody
                                font.pixelSize: 11
                                color: Theme.m3onSurfaceVariant
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.label
                            font.family: Theme.fontBody
                            font.pixelSize: 12
                            color: Theme.m3onSurfaceVariant
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        anchors.topMargin: 2
                        spacing: 16

                        Key { keys: "↑↓"; label: "move" }
                        Key { keys: "↵"; label: Launcher.mode === "run" ? "run" : "open" }
                        Key { keys: "⇥"; label: "mode" }
                        Key { visible: Launcher.mode === "run"; keys: "⇧↵"; label: "in terminal" }
                        Key { keys: "esc"; label: "close" }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: win.modeInfo[Launcher.mode].label + (Launcher.mode === "run" ? "" : "  ·  " + Launcher.results.length)
                            font.family: Theme.fontBody
                            font.pixelSize: 12
                            color: Theme.m3onSurfaceVariant
                        }
                    }
                }
            }
        }
    }
}
