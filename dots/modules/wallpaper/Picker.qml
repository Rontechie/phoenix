pragma ComponentBehavior: Bound
import QtQuick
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
        property bool open: Wallpapers.pickerOpen && focusedHere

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
        WlrLayershell.namespace: "phoenix-picker"
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onOpenChanged: {
            if (open) Qt.callLater(() => searchInput.forceActiveFocus());
        }

        readonly property var schemes: [
            { label: "Tonal spot", value: "scheme-tonal-spot" },
            { label: "Expressive", value: "scheme-expressive" },
            { label: "Vibrant", value: "scheme-vibrant" },
            { label: "Neutral", value: "scheme-neutral" },
            { label: "Fidelity", value: "scheme-fidelity" },
            { label: "Content", value: "scheme-content" },
            { label: "Rainbow", value: "scheme-rainbow" },
            { label: "Fruit salad", value: "scheme-fruit-salad" },
            { label: "Mono", value: "scheme-monochrome" }
        ]
        readonly property var intervals: [
            { label: "5 min", value: 5 },
            { label: "15 min", value: 15 },
            { label: "30 min", value: 30 },
            { label: "1 h", value: 60 }
        ]

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: Wallpapers.pickerOpen = false

            MouseArea {
                anchors.fill: parent
                onClicked: Wallpapers.pickerOpen = false
            }

            Rectangle {
                id: panel
                width: Math.min(parent.width - 48, 1160)
                height: Math.min(parent.height - 110, 580)
                anchors.centerIn: parent
                anchors.verticalCenterOffset: Config.barAtBottom ? -20 : 24
                radius: Theme.radiusXl
                color: Theme.surfaceContainer
                border.width: 1
                border.color: Qt.alpha(Theme.outlineVariant, 0.5)

                opacity: win.open ? 1 : 0
                scale: win.open ? 1 : 0.92
                transformOrigin: Item.Center
                Behavior on opacity {
                    NumberAnimation { duration: Theme.durFast }
                }
                Behavior on scale {
                    NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                }

                MouseArea {
                    anchors.fill: parent
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 20

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 14

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: "Wallpapers"
                                font.family: Theme.fontDisplay
                                font.pixelSize: 28
                                font.weight: Font.Bold
                                color: Theme.m3onSurface
                            }
                            Item { Layout.fillWidth: true }

                            Rectangle {
                                Layout.preferredWidth: 250
                                Layout.preferredHeight: 44
                                radius: Theme.pill(height)
                                color: Theme.surfaceContainerHighest

                                MaterialIcon {
                                    id: searchIcon
                                    anchors.left: parent.left
                                    anchors.leftMargin: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "search"
                                    size: 20
                                    color: Theme.m3onSurfaceVariant
                                }
                                Text {
                                    anchors.left: searchInput.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: searchInput.text === ""
                                    text: "Search"
                                    font.family: Theme.fontBody
                                    font.pixelSize: 14
                                    color: Theme.m3onSurfaceVariant
                                }
                                TextInput {
                                    id: searchInput
                                    anchors.left: searchIcon.right
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    clip: true
                                    selectByMouse: true
                                    font.family: Theme.fontBody
                                    font.pixelSize: 14
                                    color: Theme.m3onSurface
                                    selectionColor: Theme.primary
                                    selectedTextColor: Theme.m3onPrimary
                                    onTextChanged: Wallpapers.searchQuery = text
                                    Keys.onReturnPressed: Wallpapers.applyFirst()
                                    KeyNavigation.down: grid

                                    Connections {
                                        target: Wallpapers
                                        function onSearchQueryChanged() {
                                            if (searchInput.text !== Wallpapers.searchQuery)
                                                searchInput.text = Wallpapers.searchQuery;
                                        }
                                    }
                                }
                            }

                            PillButton {
                                icon: "shuffle"
                                size: 44
                                onClicked: Wallpapers.randomWallpaper()
                            }
                            PillButton {
                                icon: "close"
                                size: 44
                                onClicked: Wallpapers.pickerOpen = false
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            GridView {
                                id: grid
                                anchors.fill: parent
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds
                                model: Wallpapers.entries
                                readonly property int cols: Math.max(2, Math.floor(width / 210))
                                cellWidth: Math.floor(width / cols)
                                cellHeight: Math.round(cellWidth * 0.64)

                                Keys.onReturnPressed: {
                                    if (currentItem) Wallpapers.apply(currentItem.modelData.path);
                                }
                                Keys.onSpacePressed: {
                                    if (currentItem) Wallpapers.apply(currentItem.modelData.path);
                                }

                                delegate: Item {
                                    id: cell
                                    required property var modelData
                                    required property int index
                                    width: grid.cellWidth
                                    height: grid.cellHeight

                                    WallCard {
                                        anchors.fill: parent
                                        anchors.margins: 6
                                        path: cell.modelData.path
                                        name: cell.modelData.name
                                        current: Wallpapers.path === cell.modelData.path
                                        focusRing: grid.activeFocus && cell.GridView.isCurrentItem
                                        onClicked: {
                                            grid.currentIndex = cell.index;
                                            Wallpapers.apply(cell.modelData.path);
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                visible: grid.contentHeight > grid.height
                                x: parent.width - width
                                y: grid.visibleArea.yPosition * grid.height
                                width: 4
                                height: Math.max(28, grid.visibleArea.heightRatio * grid.height)
                                radius: Theme.r(2)
                                color: Qt.alpha(Theme.m3onSurfaceVariant, 0.4)
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                visible: Wallpapers.entries.length === 0 && !Wallpapers.loading
                                spacing: 8

                                MaterialIcon {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Wallpapers.searchQuery !== "" ? "search_off" : "image_not_supported"
                                    size: 48
                                    color: Theme.m3onSurfaceVariant
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Wallpapers.searchQuery !== "" ? "No matches" : "No images in this folder"
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 18
                                    color: Theme.m3onSurface
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    visible: Wallpapers.searchQuery === ""
                                    text: Wallpapers.folder
                                    font.family: Theme.fontBody
                                    font.pixelSize: 12
                                    color: Theme.m3onSurfaceVariant
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideMiddle
                            text: Wallpapers.entries.length + (Wallpapers.entries.length === 1 ? " wallpaper" : " wallpapers")
                                  + (Wallpapers.searchQuery !== "" ? " of " + Wallpapers.total : "")
                                  + "  ·  " + Wallpapers.folder
                            font.family: Theme.fontBody
                            font.pixelSize: 12
                            color: Theme.m3onSurfaceVariant
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 300
                        Layout.fillHeight: true
                        radius: Theme.radiusLg
                        color: Theme.surfaceContainerHigh

                        Flickable {
                            id: side
                            anchors.fill: parent
                            anchors.margins: 16
                            clip: true
                            contentWidth: width
                            contentHeight: col.implicitHeight
                            boundsBehavior: Flickable.StopAtBounds

                            ColumnLayout {
                                id: col
                                width: side.width
                                spacing: 10

                                component Label: Text {
                                    Layout.topMargin: 6
                                    font.family: Theme.fontBody
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                    font.letterSpacing: 0.8
                                    color: Theme.primary
                                }

                                Label { text: "COLORS" }

                                Capsule {
                                    PillButton {
                                        icon: "dark_mode"
                                        label: "Dark"
                                        size: 32
                                        toggled: Wallpapers.dark
                                        onClicked: Wallpapers.setDark(true)
                                    }
                                    PillButton {
                                        icon: "light_mode"
                                        label: "Light"
                                        size: 32
                                        toggled: !Wallpapers.dark
                                        onClicked: Wallpapers.setDark(false)
                                    }
                                }

                                Flow {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: childrenRect.height
                                    spacing: 6

                                    Repeater {
                                        model: win.schemes
                                        Chip {
                                            required property var modelData
                                            label: modelData.label
                                            selected: Wallpapers.scheme === modelData.value
                                            onClicked: Wallpapers.setScheme(modelData.value)
                                        }
                                    }
                                }

                                SwitchRow {
                                    Layout.fillWidth: true
                                    label: "Theme from wallpaper"
                                    hint: "Runs matugen whenever the wallpaper changes"
                                    checked: Wallpapers.theming
                                    onToggled: v => Wallpapers.setTheming(v)
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: msg.implicitHeight + 16
                                    visible: Wallpapers.themeBusy || Wallpapers.themeFailed
                                    radius: Theme.radiusSm
                                    color: Wallpapers.themeFailed && !Wallpapers.themeBusy ? Theme.tertiaryContainer : Theme.secondaryContainer

                                    Text {
                                        id: msg
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.margins: 12
                                        wrapMode: Text.WrapAnywhere
                                        maximumLineCount: 4
                                        elide: Text.ElideRight
                                        text: Wallpapers.themeBusy ? "Generating colors..." : "matugen failed: " + Wallpapers.themeLog
                                        font.family: Theme.fontBody
                                        font.pixelSize: 12
                                        color: Wallpapers.themeFailed && !Wallpapers.themeBusy ? Theme.m3onTertiaryContainer : Theme.m3onSecondaryContainer
                                    }
                                }

                                Label { text: "DISPLAY"; Layout.topMargin: 14 }

                                Capsule {
                                    PillButton {
                                        label: "Fill"
                                        size: 32
                                        toggled: Wallpapers.fill === "crop"
                                        onClicked: Wallpapers.setFill("crop")
                                    }
                                    PillButton {
                                        label: "Fit"
                                        size: 32
                                        toggled: Wallpapers.fill === "fit"
                                        onClicked: Wallpapers.setFill("fit")
                                    }
                                    PillButton {
                                        label: "Stretch"
                                        size: 32
                                        toggled: Wallpapers.fill === "stretch"
                                        onClicked: Wallpapers.setFill("stretch")
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: "Dim"
                                        font.family: Theme.fontBody
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        color: Theme.m3onSurface
                                    }
                                    Item { Layout.fillWidth: true }
                                    Text {
                                        text: Math.round(Wallpapers.dim * 100) + "%"
                                        font.family: Theme.fontBody
                                        font.pixelSize: 13
                                        color: Theme.m3onSurfaceVariant
                                    }
                                }
                                Slider {
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 0.8
                                    value: Wallpapers.dim
                                    onMoved: v => Wallpapers.setDim(v)
                                }

                                Label { text: "SLIDESHOW"; Layout.topMargin: 14 }

                                SwitchRow {
                                    Layout.fillWidth: true
                                    label: "Change automatically"
                                    checked: Wallpapers.slideshow
                                    onToggled: v => Wallpapers.setSlideshow(v)
                                }

                                Flow {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: Wallpapers.slideshow ? childrenRect.height : 0
                                    opacity: Wallpapers.slideshow ? 1 : 0
                                    visible: opacity > 0.01
                                    spacing: 6

                                    Behavior on opacity {
                                        NumberAnimation { duration: Theme.durFast }
                                    }

                                    Repeater {
                                        model: win.intervals
                                        Chip {
                                            required property var modelData
                                            label: modelData.label
                                            selected: Wallpapers.intervalMin === modelData.value
                                            onClicked: Wallpapers.setIntervalMin(modelData.value)
                                        }
                                    }
                                }

                                SwitchRow {
                                    Layout.fillWidth: true
                                    visible: Wallpapers.slideshow
                                    label: "Shuffle"
                                    hint: "Off = go through the folder in order"
                                    checked: Wallpapers.shuffle
                                    onToggled: v => Wallpapers.setShuffle(v)
                                }

                                Label { text: "SOURCE"; Layout.topMargin: 14 }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 40
                                        radius: Theme.pill(height)
                                        color: Theme.surfaceContainerHighest

                                        TextInput {
                                            id: folderInput
                                            anchors.fill: parent
                                            anchors.leftMargin: 16
                                            anchors.rightMargin: 16
                                            verticalAlignment: TextInput.AlignVCenter
                                            clip: true
                                            selectByMouse: true
                                            text: Wallpapers.folder
                                            font.family: Theme.fontBody
                                            font.pixelSize: 13
                                            color: Theme.m3onSurface
                                            selectionColor: Theme.primary
                                            selectedTextColor: Theme.m3onPrimary
                                            onAccepted: {
                                                Wallpapers.setFolder(text);
                                                searchInput.forceActiveFocus();
                                            }

                                            Connections {
                                                target: Wallpapers
                                                function onFolderChanged() {
                                                    folderInput.text = Wallpapers.folder;
                                                }
                                            }
                                        }
                                    }
                                    PillButton {
                                        icon: "restart_alt"
                                        size: 40
                                        onClicked: Wallpapers.resetFolder()
                                    }
                                }

                                SwitchRow {
                                    Layout.fillWidth: true
                                    label: "Newest first"
                                    checked: Wallpapers.newestFirst
                                    onToggled: v => Wallpapers.setNewestFirst(v)
                                }

                                Label { text: "BAR"; Layout.topMargin: 14 }

                                Flow {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: childrenRect.height
                                    spacing: 6

                                    Repeater {
                                        model: [
                                            { label: "Island", value: "island" },
                                            { label: "Floating", value: "floating" },
                                            { label: "Solid", value: "solid" },
                                            { label: "Hug", value: "hug" },
                                            { label: "Notch", value: "notch" }
                                        ]
                                        Chip {
                                            required property var modelData
                                            label: modelData.label
                                            selected: BarPrefs.style === modelData.value
                                            onClicked: BarPrefs.setStyle(modelData.value)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
