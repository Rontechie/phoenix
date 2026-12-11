import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.modules.bar.clock
import qs.modules.settings
import qs.services
import qs.theme

Segment {
    id: root
    required property string wid
    property var ctx: null
    property bool grouped: false
    property bool inPill: false
    property bool bare: false
    property real k: 1
    function rc(v) { return v < 0 ? v : v / k; }

    readonly property bool isBarWidget: true

    HoverHandler {
        id: mediaHover
        enabled: root.wid === "media" && Prefs.mediaHoverCard
    }
    HoverHandler {
        id: netHover
        enabled: root.wid === "network" && Prefs.netHoverCard
        onHoveredChanged: if (root.ctx && root.ctx.hub) root.ctx.hub.setHover("network", hovered)
    }
    HoverHandler {
        id: btHover
        enabled: root.wid === "bluetooth" && Prefs.bluetoothHoverCard
        onHoveredChanged: if (root.ctx && root.ctx.hub) root.ctx.hub.setHover("bluetooth", hovered)
    }
    HoverHandler {
        id: statsHover
        enabled: root.wid === "stats" && Prefs.statsHoverCard
        onHoveredChanged: if (root.ctx && root.ctx.hub) root.ctx.hub.setHover("stats", hovered)
    }
    HoverHandler {
        id: batHover
        enabled: root.wid === "battery" && Prefs.batteryHoverCard
        onHoveredChanged: if (root.ctx && root.ctx.hub) root.ctx.hub.setHover("battery", hovered)
    }
    Component.onCompleted: if (ctx && ctx.hub) ctx.hub.register(wid, root)
    onCtxChanged: if (ctx && ctx.hub) ctx.hub.register(wid, root)
    Component.onDestruction: if (ctx && ctx.hub) ctx.hub.unregister(wid, root)
    readonly property bool shown: ctx ? ctx.widgetShown(wid) : false
    visible: shown

    readonly property bool seg: Prefs.barSegments
    readonly property int pillH: grouped && (inPill || !seg) ? 32 : 40
    readonly property bool faceBattery: wid === "battery" && !Prefs.phoneStatus && Prefs.batteryStyle !== "default"
    readonly property bool ownPill: bare || wid === "clock"
    readonly property bool onCapsule: (wid === "window" && bare) ? false
        : seg ? (filled || inPill || (bare && wid === "media"))
        : (bare && wid === "media") ? true : Prefs.barCapsules
    readonly property color fg: onCapsule ? BarPrefs.capsuleFg : Theme.m3onSurface
    readonly property color fgDim: onCapsule ? BarPrefs.capsuleFgDim : Theme.m3onSurfaceVariant
    readonly property color ink: onCapsule && BarPrefs.capsuleTinted ? fg : Theme.primary

    implicitHeight: Math.round((inPill ? 32 : 40) * k)
    filled: ownPill ? false : faceBattery ? (Prefs.batteryStyle === "text" && seg) : seg
    pad: {
        let v = seg ? 10 : 0;
        if (ownPill) v = 0;
        else if (faceBattery) v = Prefs.batteryStyle === "text" && seg ? 10 : 0;
        else if (wid === "launcher" || wid === "buttons" || wid === "media") v = seg && !inPill ? 4 : 0;
        else if (wid === "notifs") v = 0;     
        return Math.round(v * k);
    }
    property bool mediaPinned: false
    readonly property bool mediaClick: wid === "media" && Prefs.mediaHoverCard && Media.active
    onMediaClickChanged: if (!mediaClick) mediaPinned = false
    clickable: mediaClick || wid === "notifs" || (Prefs.dashOnClick && ((wid === "battery" && !Prefs.phoneStatus) || wid === "date" || wid === "stats"))
    onClicked: {
        if (wid === "media") mediaPinned = !mediaPinned;
        else if (wid === "notifs") SidebarState.toggle();
        else DashboardState.toggle();
    }

    readonly property var audio: wid === "volume" && Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.audio : null
    readonly property real volume: audio ? audio.volume : 0
    readonly property bool muted: audio ? audio.muted : false
    readonly property var battery: UPower.displayDevice
    readonly property real batteryPct: battery ? battery.percentage : 0
    readonly property bool charging: battery ? battery.state === UPowerDeviceState.Charging : false

    function volumeIcon() {
        if (muted || volume <= 0) return "volume_off";
        if (volume < 0.34) return "volume_mute";
        if (volume < 0.67) return "volume_down";
        return "volume_up";
    }
    function batteryIcon() {
        if (charging) return "battery_charging_full";
        if (batteryPct > 0.85) return "battery_full";
        if (batteryPct > 0.55) return "battery_5_bar";
        if (batteryPct > 0.30) return "battery_3_bar";
        if (batteryPct > 0.12) return "battery_1_bar";
        return "battery_alert";
    }

    PwObjectTracker {
        objects: root.wid === "volume" && Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }

    Item {
        Layout.alignment: Qt.AlignVCenter
        Layout.rightMargin: root.wid === "workspaces" && !root.seg && root.grouped && !root.isLast ? Math.round(8 * root.k) : 0
        implicitWidth: loader.item ? loader.item.width * root.k : 0
        implicitHeight: loader.item ? loader.item.height * root.k : 0

      LazyLoader {
        active: root.wid === "media" && Prefs.mediaHoverCard && root.shown
        MediaPopup {
            anchorItem: root
            hoverSource: mediaHover.hovered
            atBottom: Config.barAtBottom
            pinned: root.mediaPinned
            onCloseRequested: root.mediaPinned = false
            onEqToggleRequested: root.mediaPinned = !root.mediaPinned
        }
      }

      Loader {
        id: loader
        scale: root.k
        transformOrigin: Item.TopLeft
        active: root.shown
        sourceComponent: {
            switch (root.wid) {
            case "launcher": return cLauncher;
            case "workspaces": return cWorkspaces;
            case "buttons": return cButtons;
            case "window": return cWindow;
            case "media": return cMedia;
            case "volume": return cVolume;
            case "network": return cNetwork;
            case "bluetooth": return cBluetooth;
            case "battery": return Prefs.phoneStatus ? cPhoneBattery : root.faceBattery ? cBatteryFace : cBattery;
            case "date": return cDate;
            case "stats": return cStats;
            case "notifs": return cNotifs;
            case "clock": return BarPrefs.clockStyle === "default" ? cClock : cClockFace;
            }
            return null;
        }
      }
    }

    Component {
        id: cLauncher
        LauncherButton {
            size: 32
            rTL: root.rc(root.cTL)
            rTR: root.rc(root.cTR)
            rBL: root.rc(root.cBL)
            rBR: root.rc(root.cBR)
            onClicked: Apps.openLauncher()
        }
    }

    Component {
        id: cWorkspaces
        WorkspacePills {}
    }

    Component {
        id: cButtons
        RowLayout {
            spacing: 4
            PillButton {
                id: btnWall
                visible: Prefs.showWallpaperBtn
                icon: "wallpaper"
                size: 32
                rTL: root.rc(root.cTL)
                rBL: root.rc(root.cBL)
                rTR: btnSettings.visible ? root.rc(root.seam) : root.rc(root.cTR)
                rBR: btnSettings.visible ? root.rc(root.seam) : root.rc(root.cBR)
                toggled: Wallpapers.pickerOpen
                onClicked: Wallpapers.pickerOpen = !Wallpapers.pickerOpen
            }
            PillButton {
                id: btnSettings
                visible: Prefs.showSettingsBtn
                icon: "tune"
                size: 32
                rTR: root.rc(root.cTR)
                rBR: root.rc(root.cBR)
                rTL: btnWall.visible ? root.rc(root.seam) : root.rc(root.cTL)
                rBL: btnWall.visible ? root.rc(root.seam) : root.rc(root.cBL)
                toggled: SettingsState.open
                onClicked: SettingsState.toggle()
            }
        }
    }

    Component {
        id: cWindow
        Item {
            implicitWidth: Math.min(title.implicitWidth, Prefs.windowTitleMax)
            implicitHeight: title.implicitHeight
            Text {
                id: title
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                text: root.ctx ? root.ctx.winTitle : ""
                elide: Text.ElideRight
                font.family: Theme.fontBody
                font.pixelSize: 13 * Prefs.barFontScale
                font.weight: Prefs.barFontWeight
                color: root.fg
            }
        }
    }

    readonly property bool mediaLive: Media.playing || !Prefs.mediaIdle

    Component {
        id: cMedia
        Capsule {
            implicitHeight: root.pillH
            pad: root.bare ? 4 : 0
            color: root.bare ? Config.fade(BarPrefs.capsuleBg, (Prefs.barCapsules || Prefs.barSegments) ? Prefs.barCapsuleOpacity : 0) : "transparent"
            border.width: root.bare && !Prefs.barSegments ? Prefs.barModuleBorder : 0
            Item {
                Layout.leftMargin: 6
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: Prefs.mediaArt ? root.pillH - 12 : 22
                Layout.preferredHeight: Prefs.mediaArt ? root.pillH - 12 : 22
                ArtImage {
                    anchors.fill: parent
                    visible: Prefs.mediaArt && Media.art !== "" && root.mediaLive
                    radius: Theme.r(9)
                    decodeWidth: 96
                    source: Media.art
                }
                MaterialIcon {
                    anchors.centerIn: parent
                    visible: !(Prefs.mediaArt && Media.art !== "" && root.mediaLive)
                    text: "music_note"
                    size: 18
                    color: root.ink
                }
            }
            Text {
                text: root.mediaLive ? Media.title : "No media"
                Layout.maximumWidth: Prefs.mediaVisualizer && root.mediaLive ? 130 : 150
                Layout.leftMargin: 2
                Layout.rightMargin: Prefs.mediaVisualizer && root.mediaLive ? 0 : 16
                elide: Text.ElideRight
                font.family: Theme.fontBody
                font.pixelSize: 13 * Prefs.barFontScale
                font.weight: Prefs.barFontWeight
                color: root.fg
            }
            MediaVisualizer {
                visible: Prefs.mediaVisualizer && root.mediaLive
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 4
                Layout.rightMargin: 12
                count: 5
                barWidth: 2.5
                gap: 2
                minHeight: 1.5
                maxHeight: 6
                color: root.ink
            }
        }
    }

    Component {
        id: cVolume
        Item {
            implicitWidth: volRow.implicitWidth
            implicitHeight: 32
            RowLayout {
                id: volRow
                anchors.centerIn: parent
                spacing: 4
                MaterialIcon {
                    text: root.volumeIcon()
                    size: 20
                    fill: 1
                    color: root.muted ? root.fgDim : root.fg
                }
                Text {
                    visible: Prefs.showVolumePercent
                    text: Math.round(root.volume * 100)
                    font.family: Theme.fontBody
                    font.pixelSize: 13 * Prefs.barFontScale
                    font.weight: Prefs.barFontWeight
                    color: root.fg
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton) {
                        if (root.audio) root.audio.muted = !root.audio.muted;
                    } else {
                        SidebarState.toggle();
                    }
                }
                onWheel: wheel => {
                    if (!root.audio) return;
                    const inc = Math.max(1, Prefs.volumeStep) / 100;
                    const step = wheel.angleDelta.y > 0 ? inc : -inc;
                    root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + step));
                }
            }
        }
    }

    Component {
        id: cNetwork
        PhoneNetwork {}
    }

    Component {
        id: cBluetooth
        PhoneBluetooth {}
    }

    Component {
        id: cPhoneBattery
        PhoneBattery {}
    }

    Component {
        id: cBattery
        RowLayout {
            spacing: 4
            MaterialIcon {
                text: root.batteryIcon()
                size: 20
                fill: 1
                color: root.batteryPct <= 0.12 && !root.charging ? Theme.tertiary : root.fg
            }
            Text {
                visible: Prefs.showBatteryPercent
                text: Math.round(root.batteryPct * 100)
                font.family: Theme.fontBody
                font.pixelSize: 13 * Prefs.barFontScale
                font.weight: Prefs.barFontWeight
                color: root.fg
            }
        }
    }

    Component {
        id: cBatteryFace
        BatteryFace {
            style: Prefs.batteryStyle === "default" ? "classic" : Prefs.batteryStyle
            level: root.batteryPct
            charging: root.battery ? (root.battery.state === UPowerDeviceState.Charging || root.battery.state === UPowerDeviceState.FullyCharged) : false
            activelyCharging: root.charging && root.battery && root.battery.changeRate > 0.5
            showPercent: Prefs.showBatteryPercent
            showIcon: Prefs.batteryShowIcon
            rTL: Prefs.barSegments ? root.rc(root.topLeftRadius) : -1
            rTR: Prefs.barSegments ? root.rc(root.topRightRadius) : -1
            rBL: Prefs.barSegments ? root.rc(root.bottomLeftRadius) : -1
            rBR: Prefs.barSegments ? root.rc(root.bottomRightRadius) : -1
        }
    }

    Component {
        id: cNotifs
        Item {
            readonly property real h: root.inPill ? 32 : 40
            implicitWidth: Math.max(h, notifNum.implicitWidth + 18)
            implicitHeight: 32

            Text {
                id: notifNum
                anchors.centerIn: parent
                text: Notifs.list.length > 99 ? "99+" : Notifs.list.length
                font.family: Theme.fontBody
                font.pixelSize: 13 * Prefs.barFontScale
                font.weight: Font.Bold
                color: root.fg
            }
        }
    }

    Component {
        id: cStats
        Item {
            implicitWidth: statsRow.implicitWidth
            implicitHeight: 32

            RowLayout {
                id: statsRow
                anchors.centerIn: parent
                spacing: Prefs.statsNumbers ? 10 : 6

                Repeater {
                    model: ["cpu", "mem", "disk"]
                    delegate: StatCircle {
                        id: stat
                        required property string modelData
                        visible: modelData === "cpu" ? Prefs.statsCpu
                            : modelData === "mem" ? Prefs.statsMem : Prefs.statsDisk
                        value: modelData === "cpu" ? SystemStats.cpu
                            : modelData === "mem" ? SystemStats.mem : SystemStats.disk
                        icon: modelData === "cpu" ? "memory"
                            : modelData === "mem" ? "memory_alt" : "hard_drive"
                        warnAt: modelData === "disk" ? 90 : 85
                        accent: root.ink
                        track: Qt.alpha(root.fgDim, 0.2)
                        iconColor: root.fgDim
                        numberColor: root.fg
                        showNumber: Prefs.statsNumbers
                    }
                }
            }
        }
    }

    Component {
        id: cDate
        Text {
            text: Qt.formatDateTime(root.ctx ? root.ctx.now : new Date(), Prefs.dateFormat)
            font.family: Theme.fontBody
            font.pixelSize: 13 * Prefs.barFontScale
            font.weight: Prefs.barFontWeight
            color: root.fgDim
        }
    }

    Component {
        id: cClock
        Rectangle {
            implicitWidth: timeText.implicitWidth + 28
            implicitHeight: root.pillH
            radius: Theme.pill(height)
            topLeftRadius: root.grouped && Prefs.barSegments ? root.rc(root.topLeftRadius) : radius
            bottomLeftRadius: topLeftRadius
            topRightRadius: root.grouped && Prefs.barSegments ? root.rc(root.topRightRadius) : radius
            bottomRightRadius: topRightRadius
            color: Prefs.barClockAccent ? Theme.primary : Config.fade(BarPrefs.capsuleBg, Prefs.barCapsuleOpacity)
            border.width: Prefs.barModuleBorder
            border.color: Qt.alpha(Theme.outlineVariant, 0.9)

            Text {
                id: timeText
                anchors.centerIn: parent
                text: Qt.formatDateTime(root.ctx ? root.ctx.now : new Date(), (Config.use24h ? "HH:mm" : "h:mm") + (Prefs.clockSeconds ? ":ss" : "") + (Config.use24h ? "" : " AP"))
                font.family: Theme.fontDisplay
                font.pixelSize: 16 * Prefs.barFontScale
                font.weight: Font.Bold
                color: Prefs.barClockAccent ? Theme.m3onPrimary : BarPrefs.capsuleFg
            }

            MouseArea {
                anchors.fill: parent
                enabled: Prefs.dashOnClick
                cursorShape: Qt.PointingHandCursor
                onClicked: DashboardState.toggle()
            }
        }
    }

    Component {
        id: cClockFace
        ClockFace { ctx: root.ctx }
    }
}
