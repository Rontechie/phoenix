import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.Mpris
import qs.components
import qs.config
import qs.services
import qs.theme

PopupWindow {
    id: popup

    required property Item anchorItem
    property bool hoverSource: false      
    property bool atBottom: false         
    property bool pinned: false           
    signal closeRequested()
    signal eqToggleRequested()

    readonly property bool cardHovered: cardHover.hovered
    readonly property bool wanted: (hoverSource || cardHovered || pinned) && Media.active
    property bool open: false

    onWantedChanged: {
        if (wanted) {
            closeT.stop();
            openT.restart();
        } else {
            openT.stop();
            closeT.restart();
        }
    }
    Timer { id: openT; interval: 140; onTriggered: popup.open = true }
    Timer { id: closeT; interval: 300; onTriggered: popup.open = false }

    readonly property int gapPx: 8
    readonly property bool hasArt: Media.art !== ""
    readonly property color fg: hasArt ? "white" : Theme.m3onPrimaryContainer
    readonly property color fgDim: hasArt ? Qt.rgba(1, 1, 1, 0.78) : Qt.alpha(Theme.m3onPrimaryContainer, 0.75)

    visible: open && anchorItem !== null
    color: "transparent"
    readonly property int cardH: 306
    readonly property int eqW: 400
    readonly property int eqH: 372
    readonly property int eqGap: 6                  
    readonly property bool eqShown: pinned && Media.active
    implicitWidth: 400 + (eqShown ? eqGap + eqW : 0)
    readonly property int bodyH: Math.max(cardH, eqShown ? eqH : 0)
    implicitHeight: bodyH + gapPx
    readonly property real cardEdgeR: eqShown ? Theme.r(6) : Theme.r(28)
    readonly property real eqTopLeftR: atBottom ? Theme.r(28) : Theme.r(6)
    readonly property real eqBottomLeftR: atBottom ? Theme.r(6) : Theme.r(28)
    anchor.item: anchorItem
    anchor.rect.x: anchorItem ? anchorItem.width / 2 - 200 : 0
    anchor.rect.y: 0
    anchor.rect.width: 400
    anchor.rect.height: anchorItem ? anchorItem.height : 0
    anchor.edges: (atBottom ? Edges.Top : Edges.Bottom) | Edges.Left
    anchor.gravity: (atBottom ? Edges.Top : Edges.Bottom) | Edges.Right
    anchor.adjustment: PopupAdjustment.Slide | PopupAdjustment.Flip

    onVisibleChanged: {
        if (visible) {
            Media.tracking++;
            enter.restart();
        } else {
            Media.tracking--;
            t = 0;
        }
    }
    Component.onDestruction: {
        if (visible) Media.tracking--;
        if (eqWatching) EasyEffects.watching--;
    }

    property bool eqWatching: false
    readonly property bool eqOn: visible && eqShown
    onEqOnChanged: {
        if (eqOn) ensureSel();
        if (eqOn && !eqWatching) { eqWatching = true; EasyEffects.watching++; }
        else if (!eqOn && eqWatching) { eqWatching = false; EasyEffects.watching--; }
    }

    property real t: 0
    NumberAnimation {
        id: enter
        target: popup
        property: "t"
        from: 0
        to: 1
        duration: 260
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.spatial
    }


    component GTile: Rectangle {
        id: g
        property real rtl: Theme.r(8)
        property real rtr: Theme.r(8)
        property real rbl: Theme.r(8)
        property real rbr: Theme.r(8)
        property bool clickable: false
        property bool enabledTile: true
        readonly property bool pressed: gm.pressed
        readonly property bool hovered: gm.containsMouse
        signal clicked()

        function sq(r) { return r >= Theme.r(20) ? Theme.r(14) : Theme.r(18); }
        topLeftRadius: pressed ? sq(rtl) : rtl
        topRightRadius: pressed ? sq(rtr) : rtr
        bottomLeftRadius: pressed ? sq(rbl) : rbl
        bottomRightRadius: pressed ? sq(rbr) : rbr
        color: Theme.surfaceContainerHighest
        opacity: enabledTile ? 1 : 0.4

        Behavior on topLeftRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on topRightRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on bottomLeftRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on bottomRightRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on color { ColorAnimation { duration: Theme.durFast } }

        Rectangle {
            anchors.fill: parent
            visible: g.clickable
            topLeftRadius: g.topLeftRadius
            topRightRadius: g.topRightRadius
            bottomLeftRadius: g.bottomLeftRadius
            bottomRightRadius: g.bottomRightRadius
            color: Theme.m3onSurface
            opacity: g.pressed ? 0.1 : (g.hovered ? 0.06 : 0)
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }
        MouseArea {
            id: gm
            anchors.fill: parent
            enabled: g.clickable && g.enabledTile
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: g.clicked()
        }
    }

    component RoundBtn: Item {
        id: rb
        property string icon: ""
        property bool tonal: true
        property bool on: false
        property bool enabledBtn: true
        property int size: 30
        signal clicked()
        implicitWidth: size
        implicitHeight: size
        opacity: enabledBtn ? 1 : 0.35
        Rectangle {
            anchors.fill: parent
            radius: rbm.pressed ? Theme.r(9) : height / 2
            scale: rbm.pressed ? 0.92 : 1
            color: rb.on ? Theme.primary : (rb.tonal ? Theme.secondaryContainer : "transparent")
            Behavior on radius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
            Behavior on scale { NumberAnimation { duration: Theme.durFast } }
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.m3onSurface
                opacity: rbm.pressed ? 0.1 : (rbm.containsMouse ? 0.07 : 0)
            }
        }
        MaterialIcon {
            anchors.centerIn: parent
            text: rb.icon
            size: Math.round(rb.size * 0.62)
            fill: rb.on ? 1 : 0
            color: rb.on ? Theme.m3onPrimary : (rb.tonal ? Theme.m3onSecondaryContainer : Theme.m3onSurfaceVariant)
        }
        MouseArea {
            id: rbm
            anchors.fill: parent
            enabled: rb.enabledBtn
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: rb.clicked()
        }
    }

    component EqSlider: Item {
        id: es
        property real pos: 0
        property bool fromCenter: false
        property color gapColor: Theme.surfaceContainerHighest
        signal moved(real pos)
        signal released()
        implicitHeight: 30
        readonly property real hx: pos * (width - 4) + 2
        readonly property real cx: width / 2

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 14
            radius: 7
            color: Theme.secondaryContainer
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: es.fromCenter ? Math.min(es.hx, es.cx) : 0
            width: es.fromCenter ? Math.abs(es.hx - es.cx) : es.hx
            height: 14
            radius: 7
            color: Theme.primary
        }
        Rectangle {   
            visible: es.fromCenter
            anchors.verticalCenter: parent.verticalCenter
            x: es.cx - 1
            width: 2
            height: 14
            radius: 1
            color: Qt.alpha(Theme.m3onSecondaryContainer, 0.5)
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: es.hx - width / 2
            width: esm.pressed ? 3 : 5
            height: esm.pressed ? 30 : 26
            radius: width / 2
            color: Theme.primary
            border.width: 3
            border.color: es.gapColor
            Behavior on width { NumberAnimation { duration: 120 } }
            Behavior on height { NumberAnimation { duration: 120 } }
        }
        MouseArea {
            id: esm
            anchors.fill: parent
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            function put(mx) { es.moved(Math.max(0, Math.min(1, (mx - 2) / (es.width - 4)))); }
            onPressed: m => { EasyEffects.dragging = true; put(m.x); }
            onPositionChanged: m => { if (pressed) put(m.x); }
            onReleased: { EasyEffects.dragging = false; es.released(); }
            onCanceled: { EasyEffects.dragging = false; es.released(); }
        }
    }

    function fmtTime(sec) {
        if (!isFinite(sec) || sec < 0) return "0:00";
        const m = Math.floor(sec / 60);
        const r = Math.floor(sec % 60);
        return m + ":" + (r < 10 ? "0" : "") + r;
    }

    Rectangle {
        id: card
        x: 0
        width: 400
        height: popup.cardH
        y: popup.atBottom ? popup.bodyH - popup.cardH : popup.gapPx
        radius: Theme.r(36)
        topRightRadius: popup.eqShown ? Theme.r(10) : Theme.r(36)
        bottomRightRadius: popup.eqShown ? Theme.r(10) : Theme.r(36)
        Behavior on topRightRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on bottomRightRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        color: Theme.surfaceContainer
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.5)
        opacity: Math.min(1, popup.t * 1.6)
        scale: 0.92 + 0.08 * popup.t
        transformOrigin: popup.atBottom ? Item.Bottom : Item.Top

        HoverHandler { id: cardHover }

        GTile {
            id: coverTile
            x: 8
            y: 8
            width: 160
            height: 160
            rtl: Theme.r(28)
            color: popup.hasArt ? "transparent" : Theme.primaryContainer

            ArtImage {
                anchors.fill: parent
                visible: popup.hasArt
                radius: Theme.r(22)
                decodeWidth: 480
                source: Media.art
            }
            MaterialShape {
                visible: !popup.hasArt
                anchors.centerIn: parent
                implicitSize: 110
                shape: "Cookie9Sided"
                color: Theme.secondaryContainer
                RotationAnimator on rotation {
                    from: 0
                    to: 360
                    duration: 24000
                    loops: Animation.Infinite
                    running: popup.visible && Media.playing
                }
            }
            MaterialIcon {
                visible: !popup.hasArt
                anchors.centerIn: parent
                text: "music_note"
                size: 44
                fill: 1
                color: Theme.m3onSecondaryContainer
            }
            MaterialShape {
                x: 10
                y: parent.height - height - 10
                implicitSize: 38
                shape: "Cookie6Sided"
                color: Theme.primary
                RotationAnimator on rotation {
                    from: 0
                    to: 360
                    duration: 9000
                    loops: Animation.Infinite
                    running: popup.visible && Media.playing
                }
                MaterialIcon {
                    anchors.centerIn: parent
                    text: "music_note"
                    size: 18
                    fill: 1
                    color: Theme.m3onPrimary
                }
            }
        }

        GTile {
            id: titleTile
            x: 174
            y: 8
            width: 218
            height: 104
            rtr: popup.cardEdgeR

            Column {
                x: 14
                y: 12
                width: parent.width - 28
                spacing: 2
                Text {
                    width: parent.width
                    text: Media.title
                    maximumLineCount: 2
                    wrapMode: Text.WordWrap
                    elide: Text.ElideRight
                    font.family: Theme.fontDisplay
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurface
                }
                Text {
                    width: parent.width
                    text: Media.artist
                    elide: Text.ElideRight
                    font.family: Theme.fontBody
                    font.pixelSize: 13
                    color: Theme.m3onSurfaceVariant
                }
            }
            Row {
                x: 14
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                spacing: 5
                height: 28
                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "computer"
                    size: 15
                    color: Theme.m3onSurfaceVariant
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 110)
                    elide: Text.ElideRight
                    text: Media.identity !== "" ? Media.identity : "This computer"
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                    color: Theme.m3onSurfaceVariant
                }
            }
            RoundBtn {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                size: 30
                icon: "graphic_eq"
                on: popup.eqShown
                onClicked: popup.eqToggleRequested()
            }
        }

        GTile {
            x: 174
            y: 118
            width: 218
            height: 50
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: popup.fmtTime(Media.position)
                font.family: Theme.fontBody
                font.pixelSize: 11
                color: Theme.m3onSurfaceVariant
            }
            WavySlider {
                anchors.left: parent.left
                anchors.leftMargin: 48
                anchors.right: parent.right
                anchors.rightMargin: 48
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.primary
                trackColor: Qt.alpha(Theme.primary, 0.28)
                wavy: Media.playing
                seekable: Media.canSeek
                value: Media.progress
                onSeek: v => Media.seekTo(v)
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: popup.fmtTime(Media.length)
                font.family: Theme.fontBody
                font.pixelSize: 11
                color: Theme.m3onSurfaceVariant
            }
        }

        GTile {
            x: 8
            y: 174
            width: 93
            height: 66
            clickable: true
            enabledTile: Media.canPrevious
            color: Theme.secondaryContainer
            onClicked: Media.previous()
            MaterialIcon {
                anchors.centerIn: parent
                text: "skip_previous"
                size: 32
                fill: 1
                color: Theme.m3onSecondaryContainer
            }
        }

        GTile {
            id: playTile
            readonly property color ink: Theme.m3onPrimary
            x: 107
            y: 174
            width: 186
            height: 66
            clickable: true
            color: Theme.primary
            rtl: Media.playing ? Theme.r(22) : height / 2
            rtr: rtl
            rbl: rtl
            rbr: rtl
            onClicked: Media.toggle()

            Item {
                anchors.centerIn: parent
                width: 32
                height: 32
                opacity: Media.playing ? 1 : 0
                scale: Media.playing ? 1 : 0.6
                Behavior on opacity { NumberAnimation { duration: 160 } }
                Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
                Rectangle { x: 6; y: 4; width: 7; height: 24; radius: 3.5; color: playTile.ink }
                Rectangle { x: 19; y: 4; width: 7; height: 24; radius: 3.5; color: playTile.ink }
            }
            Item {
                anchors.centerIn: parent
                width: 32
                height: 32
                opacity: Media.playing ? 0 : 1
                scale: Media.playing ? 0.6 : 1
                Behavior on opacity { NumberAnimation { duration: 160 } }
                Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: playTile.ink
                        strokeColor: playTile.ink
                        strokeWidth: 4
                        joinStyle: ShapePath.RoundJoin
                        startX: 11
                        startY: 6
                        PathLine { x: 26; y: 16 }
                        PathLine { x: 11; y: 26 }
                        PathLine { x: 11; y: 6 }
                    }
                }
            }
        }

        GTile {
            x: 299
            y: 174
            width: 93
            height: 66
            clickable: true
            enabledTile: Media.canNext
            color: Theme.secondaryContainer
            onClicked: Media.next()
            MaterialIcon {
                anchors.centerIn: parent
                text: "skip_next"
                size: 32
                fill: 1
                color: Theme.m3onSecondaryContainer
            }
        }

        GTile {
            x: 8
            y: 246
            width: 189
            height: 52
            rbl: Theme.r(28)
            clickable: true
            enabledTile: Media.loopSupported
            readonly property bool on: Media.loop !== MprisLoopState.None
            color: on ? Theme.primaryContainer : Theme.surfaceContainerHighest
            onClicked: Media.cycleLoop()
            Row {
                anchors.centerIn: parent
                spacing: 8
                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Media.loop === MprisLoopState.Track ? "repeat_one" : "repeat"
                    size: 22
                    fill: 1
                    color: parent.parent.on ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Media.loop === MprisLoopState.Track ? "Repeat one" : (Media.loop === MprisLoopState.Playlist ? "Repeat all" : "Repeat")
                    font.family: Theme.fontBody
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: parent.parent.on ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                }
            }
        }
        GTile {
            x: 203
            y: 246
            width: 189
            height: 52
            rbr: popup.cardEdgeR
            clickable: true
            enabledTile: Media.shuffleSupported
            readonly property bool on: Media.shuffle
            color: on ? Theme.primaryContainer : Theme.surfaceContainerHighest
            onClicked: Media.toggleShuffle()
            Row {
                anchors.centerIn: parent
                spacing: 8
                MaterialIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "shuffle"
                    size: 22
                    fill: 1
                    color: parent.parent.on ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Shuffle"
                    font.family: Theme.fontBody
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: parent.parent.on ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                }
            }
        }
    }

    property int sel: -1       
    function ensureSel() {
        const n = EasyEffects.numBands;
        if (n > 0 && (sel < 0 || sel >= n)) sel = Math.floor(n / 2);
    }
    Connections {
        target: EasyEffects
        function onNumBandsChanged() { popup.ensureSel(); }
    }

    Rectangle {
        id: eqPanel
        x: 400 + popup.eqGap
        width: popup.eqW
        height: popup.eqH
        y: popup.atBottom ? popup.bodyH - popup.eqH : popup.gapPx
        radius: Theme.r(36)
        topLeftRadius: popup.atBottom ? Theme.r(36) : Theme.r(10)
        bottomLeftRadius: popup.atBottom ? Theme.r(10) : Theme.r(36)
        color: Theme.surfaceContainer
        border.width: 1
        border.color: Qt.alpha(Theme.outlineVariant, 0.5)
        visible: popup.eqShown
        opacity: Math.min(1, popup.t * 1.6)
        transformOrigin: popup.atBottom ? Item.Bottom : Item.Top

        GTile {
            id: eqHead
            x: 8
            y: 8
            width: 384
            height: 52
            rtl: popup.eqTopLeftR
            rtr: Theme.r(28)

            MaterialShape {
                id: eqBadge
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 38
                shape: EasyEffects.bypassed ? "Circle" : "Cookie9Sided"
                color: Theme.secondaryContainer
                MaterialIcon {
                    anchors.centerIn: parent
                    text: "graphic_eq"
                    size: 20
                    fill: 1
                    color: Theme.m3onSecondaryContainer
                }
            }
            Column {
                anchors.left: eqBadge.right
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
                Text {
                    text: "Equalizer"
                    font.family: Theme.fontDisplay
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurface
                }
                Text {
                    width: 170
                    elide: Text.ElideRight
                    text: EasyEffects.problem !== "" ? "EasyEffects"
                        : EasyEffects.bypassed ? "Bypassed"
                        : EasyEffects.active !== "" ? EasyEffects.active : "Custom"
                    font.family: Theme.fontBody
                    font.pixelSize: 11
                    color: Theme.m3onSurfaceVariant
                }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                Toggle {
                    visible: EasyEffects.problem === ""
                    anchors.verticalCenter: parent.verticalCenter
                    scale: 0.8
                    checked: !EasyEffects.bypassed
                    onClicked: EasyEffects.setBypass(checked)
                }
                RoundBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "close"
                    onClicked: popup.closeRequested()
                }
            }
        }

        GTile {
            visible: EasyEffects.problem !== ""
            x: 8
            y: 66
            width: 384
            height: popup.eqH - 66 - 8
            rbl: popup.eqBottomLeftR
            rbr: Theme.r(28)
            Column {
                anchors.centerIn: parent
                spacing: 14
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: EasyEffects.problem
                    font.family: Theme.fontBody
                    font.pixelSize: 14
                    color: Theme.m3onSurfaceVariant
                }
                Rectangle {
                    visible: EasyEffects.installed && !EasyEffects.running
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: startLbl.implicitWidth + 36
                    height: 40
                    radius: startMouse.pressed ? Theme.r(12) : height / 2
                    color: Theme.primary
                    Behavior on radius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
                    Text {
                        id: startLbl
                        anchors.centerIn: parent
                        text: "Start EasyEffects"
                        font.family: Theme.fontBody
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: Theme.m3onPrimary
                    }
                    MouseArea {
                        id: startMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: EasyEffects.start()
                    }
                }
            }
        }

        Item {
            id: eqBody
            visible: EasyEffects.problem === ""
            anchors.fill: parent
            opacity: EasyEffects.bypassed ? 0.45 : 1
            Behavior on opacity { NumberAnimation { duration: 160 } }

            Flickable {
                id: presetFlick
                x: 8
                y: 66
                width: 384
                height: 40
                contentWidth: presetRow.implicitWidth
                contentHeight: height
                clip: true
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                Row {
                    id: presetRow
                    spacing: 6

                    component PresetTile: GTile {
                        id: pt
                        property string label: ""
                        property string icon: ""
                        property bool selected: false
                        height: 40
                        width: ptRow.implicitWidth + 28
                        clickable: true
                        color: selected ? Theme.primaryContainer : Theme.surfaceContainerHighest
                        rtl: Theme.r(14); rtr: Theme.r(14); rbl: Theme.r(14); rbr: Theme.r(14)
                        Row {
                            id: ptRow
                            anchors.centerIn: parent
                            spacing: 6
                            MaterialIcon {
                                visible: pt.icon !== ""
                                anchors.verticalCenter: parent.verticalCenter
                                text: pt.icon
                                size: 17
                                fill: pt.selected ? 1 : 0
                                color: pt.selected ? Theme.m3onPrimaryContainer : Theme.m3onSurfaceVariant
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: pt.label
                                font.family: Theme.fontBody
                                font.pixelSize: 13
                                font.weight: pt.selected ? Font.DemiBold : Font.Medium
                                color: pt.selected ? Theme.m3onPrimaryContainer : Theme.m3onSurface
                            }
                        }
                    }

                    PresetTile {
                        visible: EasyEffects.numBands > 0
                        icon: "remove"
                        label: ""
                        onClicked: EasyEffects.stepBands(-1)
                    }
                    PresetTile {
                        visible: EasyEffects.numBands > 0
                        clickable: false
                        label: EasyEffects.numBands + " bands"
                    }
                    PresetTile {
                        visible: EasyEffects.numBands > 0
                        icon: "add"
                        label: ""
                        onClicked: EasyEffects.stepBands(1)
                    }
                    PresetTile {
                        visible: EasyEffects.numBands > 0
                        icon: "horizontal_rule"
                        label: "Flat"
                        onClicked: EasyEffects.flat()
                    }
                    PresetTile {
                        visible: EasyEffects.numBands > 0
                        icon: "unfold_more"
                        label: "Spread"
                        onClicked: EasyEffects.spread()
                    }
                    Repeater {
                        model: EasyEffects.presets
                        delegate: PresetTile {
                            required property string modelData
                            label: modelData
                            selected: modelData === EasyEffects.active
                            onClicked: EasyEffects.loadPreset(modelData)
                        }
                    }
                    Text {
                        visible: EasyEffects.presets.length === 0
                        height: 40
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 4
                        text: "No saved presets yet"
                        font.family: Theme.fontBody
                        font.pixelSize: 12
                        color: Theme.m3onSurfaceVariant
                    }
                }
                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => {
                        const d = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                        presetFlick.contentX = Math.max(0, Math.min(presetFlick.contentWidth - presetFlick.width, presetFlick.contentX - d));
                    }
                }
            }

            Text {
                visible: EasyEffects.numBands === 0
                x: 24
                y: 130
                width: parent.width - 48
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: "Add the Equalizer plugin to the output chain in EasyEffects to get the bands here."
                font.family: Theme.fontBody
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
            }

            Rectangle {
                id: graph
                visible: EasyEffects.numBands > 0
                x: 8
                y: 112
                width: parent.width - 16
                height: 120
                radius: Theme.r(8)
                color: Theme.surfaceContainerLow
                clip: true

                readonly property real padX: 14
                readonly property real padY: 16
                function xOf(f) {
                    const lo = EasyEffects.fMin, hi = EasyEffects.fMax;
                    const t = Math.log(Math.max(lo, Math.min(hi, f)) / lo) / Math.log(hi / lo);
                    return padX + t * (width - 2 * padX);
                }
                function fOf(x) {
                    const lo = EasyEffects.fMin, hi = EasyEffects.fMax;
                    const t = Math.max(0, Math.min(1, (x - padX) / (width - 2 * padX)));
                    return Number((lo * Math.pow(hi / lo, t)).toPrecision(3));
                }
                function yOf(db) {
                    const m = EasyEffects.maxDb;
                    return padY + (1 - (db + m) / (2 * m)) * (height - 2 * padY);
                }
                function dbOf(y) {
                    const m = EasyEffects.maxDb;
                    const t = Math.max(0, Math.min(1, (y - padY) / (height - 2 * padY)));
                    return Math.round(((1 - t) * 2 * m - m) * 2) / 2;
                }

                Canvas {
                    id: cv
                    anchors.fill: parent
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                    Connections {
                        target: EasyEffects
                        function onGainsChanged() { cv.requestPaint(); }
                        function onFreqsChanged() { cv.requestPaint(); }
                        function onNumBandsChanged() { cv.requestPaint(); }
                    }
                    Connections {
                        target: Theme
                        function onPrimaryChanged() { cv.requestPaint(); }
                    }
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        const grid = Qt.alpha(Theme.m3onSurfaceVariant, 0.14);

                        ctx.lineWidth = 1;
                        const dbs = [-12, -6, 0, 6, 12];
                        for (let i = 0; i < dbs.length; i++) {
                            const y = Math.round(graph.yOf(dbs[i])) + 0.5;
                            ctx.strokeStyle = dbs[i] === 0 ? Qt.alpha(Theme.m3onSurfaceVariant, 0.38) : grid;
                            ctx.beginPath();
                            ctx.moveTo(0, y);
                            ctx.lineTo(width, y);
                            ctx.stroke();
                        }
                        ctx.strokeStyle = grid;
                        const fl = [50, 100, 200, 500, 1000, 2000, 5000, 10000];
                        for (let i = 0; i < fl.length; i++) {
                            const x = Math.round(graph.xOf(fl[i])) + 0.5;
                            ctx.beginPath();
                            ctx.moveTo(x, 0);
                            ctx.lineTo(x, height);
                            ctx.stroke();
                        }

                        const n = EasyEffects.numBands;
                        if (n < 1) return;
                        const pts = [];
                        for (let i = 0; i < n; i++)
                            pts.push({ x: graph.xOf(EasyEffects.freqs[i] || 0), y: graph.yOf(EasyEffects.gains[i] || 0) });
                        pts.sort((a, b) => a.x - b.x);
                        pts.unshift({ x: 0, y: pts[0].y });
                        pts.push({ x: width, y: pts[pts.length - 1].y });

                        const trace = () => {
                            ctx.moveTo(pts[0].x, pts[0].y);
                            for (let i = 0; i < pts.length - 1; i++) {
                                const p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(pts.length - 1, i + 2)];
                                ctx.bezierCurveTo(p1.x + (p2.x - p0.x) / 6, p1.y + (p2.y - p0.y) / 6,
                                                  p2.x - (p3.x - p1.x) / 6, p2.y - (p3.y - p1.y) / 6, p2.x, p2.y);
                            }
                        };
                        const y0 = graph.yOf(0);
                        ctx.beginPath();
                        trace();
                        ctx.lineTo(width, y0);
                        ctx.lineTo(0, y0);
                        ctx.closePath();
                        ctx.fillStyle = Qt.alpha(Theme.primary, 0.2);
                        ctx.fill();

                        ctx.beginPath();
                        trace();
                        ctx.lineWidth = 2.5;
                        ctx.lineJoin = "round";
                        ctx.lineCap = "round";
                        ctx.strokeStyle = Theme.primary;
                        ctx.stroke();
                    }
                }

                Repeater {
                    model: [{ f: 100, t: "100" }, { f: 1000, t: "1k" }, { f: 10000, t: "10k" }]
                    delegate: Text {
                        required property var modelData
                        x: graph.xOf(modelData.f) + 3
                        y: graph.height - height - 3
                        text: modelData.t
                        font.family: Theme.fontBody
                        font.pixelSize: 9
                        color: Qt.alpha(Theme.m3onSurfaceVariant, 0.75)
                    }
                }
                Repeater {
                    model: [{ d: 12, t: "+12" }, { d: 0, t: "0" }, { d: -12, t: "-12" }]
                    delegate: Text {
                        required property var modelData
                        x: 5
                        y: graph.yOf(modelData.d) - (modelData.d > 0 ? 0 : modelData.d < 0 ? height : height / 2) + (modelData.d > 0 ? 2 : modelData.d < 0 ? -2 : 0)
                        text: modelData.t
                        font.family: Theme.fontBody
                        font.pixelSize: 9
                        color: Qt.alpha(Theme.m3onSurfaceVariant, 0.75)
                    }
                }

                Repeater {
                    model: EasyEffects.numBands
                    delegate: Rectangle {
                        id: node
                        required property int index
                        readonly property bool picked: index === popup.sel
                        readonly property bool live: index === gm.grab || index === gm.hov
                        property real d: (picked || live) ? 14 : (EasyEffects.numBands > 16 ? 7 : 10)
                        width: d
                        height: d
                        radius: d / 2
                        x: graph.xOf(EasyEffects.freqs[index] || 0) - d / 2
                        y: graph.yOf(EasyEffects.gains[index] || 0) - d / 2
                        color: picked ? Theme.primary : Theme.surfaceContainerHigh
                        border.width: 2
                        border.color: Theme.primary
                        Behavior on d { NumberAnimation { duration: 120 } }
                        Behavior on x { enabled: !EasyEffects.dragging; NumberAnimation { duration: 140 } }
                        Behavior on y { enabled: !EasyEffects.dragging; NumberAnimation { duration: 140 } }
                    }
                }

                Rectangle {
                    id: tip
                    readonly property int idx: gm.grab >= 0 ? gm.grab : gm.hov
                    visible: idx >= 0 && idx < EasyEffects.numBands
                    width: tipText.implicitWidth + 18
                    height: 24
                    radius: height / 2
                    color: Theme.primary
                    readonly property real nx: graph.xOf(EasyEffects.freqs[idx] || 0)
                    readonly property real ny: graph.yOf(EasyEffects.gains[idx] || 0)
                    x: Math.max(4, Math.min(graph.width - width - 4, nx - width / 2))
                    y: ny - height - 12 < 4 ? ny + 12 : ny - height - 12
                    Text {
                        id: tipText
                        anchors.centerIn: parent
                        text: EasyEffects.freqText(EasyEffects.freqs[tip.idx]) + "   " + EasyEffects.gainText(EasyEffects.gains[tip.idx] || 0)
                        font.family: Theme.fontBody
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        color: Theme.m3onPrimary
                    }
                }

                MouseArea {
                    id: gm
                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: hov >= 0 || grab >= 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                    property int hov: -1
                    property int grab: -1

                    function nearest(mx, my) {
                        let best = -1, bd = 26 * 26;
                        for (let i = 0; i < EasyEffects.numBands; i++) {
                            const dx = graph.xOf(EasyEffects.freqs[i] || 0) - mx;
                            const dy = graph.yOf(EasyEffects.gains[i] || 0) - my;
                            const d = dx * dx + dy * dy;
                            if (d <= bd) { bd = d; best = i; }
                        }
                        return best;
                    }
                    function apply(m) {
                        if (grab < 0) return;
                        if (!(m.modifiers & Qt.ControlModifier)) EasyEffects.setGain(grab, graph.dbOf(m.y));
                        if (!(m.modifiers & Qt.ShiftModifier)) EasyEffects.setFreq(grab, graph.fOf(m.x));
                    }

                    onPressed: m => {
                        grab = nearest(m.x, m.y);
                        if (grab >= 0) {
                            popup.sel = grab;
                            EasyEffects.dragging = true;
                            apply(m);
                        }
                    }
                    onPositionChanged: m => {
                        if (pressed) apply(m);
                        else hov = nearest(m.x, m.y);
                    }
                    onReleased: { grab = -1; EasyEffects.dragging = false; }
                    onCanceled: { grab = -1; EasyEffects.dragging = false; }
                    onExited: hov = -1
                    onDoubleClicked: m => {
                        const i = nearest(m.x, m.y);
                        if (i >= 0) EasyEffects.setGain(i, 0);
                    }
                    onWheel: w => {
                        const i = hov >= 0 ? hov : popup.sel;
                        if (i < 0) return;
                        const up = w.angleDelta.y > 0 ? 1 : -1;
                        if (w.modifiers & Qt.ControlModifier) EasyEffects.nudgeFreq(i, up);
                        else EasyEffects.setGain(i, (EasyEffects.gains[i] || 0) + 0.5 * up);
                        popup.sel = i;
                    }
                }
            }


            Item {
                id: bandCtl
                visible: EasyEffects.numBands > 0
                x: 8
                y: 238
                width: 384
                height: 40
                readonly property bool ok: popup.sel >= 0 && popup.sel < EasyEffects.numBands

                GTile {
                    id: prevBand
                    width: 56
                    height: 40
                    clickable: true
                    enabledTile: popup.sel > 0
                    color: Theme.secondaryContainer
                    onClicked: popup.sel = Math.max(0, popup.sel - 1)
                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "chevron_left"
                        size: 26
                        color: Theme.m3onSecondaryContainer
                    }
                }
                GTile {
                    x: 62
                    width: 384 - 56 * 3 - 18
                    height: 40
                    Text {
                        anchors.centerIn: parent
                        text: bandCtl.ok ? "Band " + (popup.sel + 1) + " of " + EasyEffects.numBands : ""
                        font.family: Theme.fontBody
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: Theme.m3onSurface
                    }
                }
                GTile {
                    x: 62 + (384 - 56 * 3 - 18) + 6
                    width: 56
                    height: 40
                    clickable: true
                    enabledTile: bandCtl.ok
                    onClicked: {   
                        EasyEffects.setGain(popup.sel, 0);
                        EasyEffects.setFreq(popup.sel, EasyEffects.spreadFreq(popup.sel, EasyEffects.numBands));
                    }
                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "restart_alt"
                        size: 22
                        color: Theme.m3onSurfaceVariant
                    }
                }
                GTile {
                    id: nextBand
                    x: 384 - 56
                    width: 56
                    height: 40
                    clickable: true
                    enabledTile: popup.sel < EasyEffects.numBands - 1
                    color: Theme.secondaryContainer
                    onClicked: popup.sel = Math.min(EasyEffects.numBands - 1, popup.sel + 1)
                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "chevron_right"
                        size: 26
                        color: Theme.m3onSecondaryContainer
                    }
                }
            }

            GTile {
                visible: EasyEffects.numBands > 0
                x: 8
                y: 284
                width: 189
                height: 80
                rbl: popup.eqBottomLeftR
                Text {
                    x: 14
                    y: 10
                    text: "Frequency"
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    y: 8
                    text: bandCtl.ok ? EasyEffects.freqText(EasyEffects.freqs[popup.sel]) : ""
                    font.family: Theme.fontDisplay
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurface
                }
                EqSlider {
                    x: 14
                    y: 38
                    width: parent.width - 28
                    enabled: bandCtl.ok
                    pos: bandCtl.ok ? Math.log(Math.max(EasyEffects.fMin, EasyEffects.freqs[popup.sel] || EasyEffects.fMin) / EasyEffects.fMin) / Math.log(EasyEffects.fMax / EasyEffects.fMin) : 0
                    onMoved: p => EasyEffects.setFreq(popup.sel, EasyEffects.fMin * Math.pow(EasyEffects.fMax / EasyEffects.fMin, p))
                }
            }
            GTile {
                visible: EasyEffects.numBands > 0
                x: 203
                y: 284
                width: 189
                height: 80
                rbr: Theme.r(28)
                Text {
                    x: 14
                    y: 10
                    text: "Gain"
                    font.family: Theme.fontBody
                    font.pixelSize: 12
                    color: Theme.m3onSurfaceVariant
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    y: 8
                    text: bandCtl.ok ? EasyEffects.gainText(EasyEffects.gains[popup.sel] || 0) : ""
                    font.family: Theme.fontDisplay
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    color: Theme.m3onSurface
                }
                EqSlider {
                    x: 14
                    y: 38
                    width: parent.width - 28
                    fromCenter: true
                    enabled: bandCtl.ok
                    pos: bandCtl.ok ? ((EasyEffects.gains[popup.sel] || 0) + EasyEffects.maxDb) / (2 * EasyEffects.maxDb) : 0.5
                    onMoved: p => EasyEffects.setGain(popup.sel, Math.round((p * 2 * EasyEffects.maxDb - EasyEffects.maxDb) * 2) / 2)
                }
            }
        }
    }
}
