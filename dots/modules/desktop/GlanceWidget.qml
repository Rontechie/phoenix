import QtQuick
import QtQuick.Effects
import qs.components
import qs.config
import qs.services
import qs.theme

Item {
    id: root

    readonly property real fs: Prefs.glanceSize
    readonly property color ink: Prefs.glanceInk === "dark" ? "#1b1b1f"
        : Prefs.glanceInk === "theme" ? Theme.m3onSurface : "white"
    readonly property bool showWeather: Prefs.glanceWeather && Weather.ready
    readonly property bool showQuote: Prefs.glanceQuote

    width: Math.max(content.implicitWidth, 40)
    height: content.implicitHeight

    readonly property real freeW: Math.max(0, parent.width - width)
    readonly property real freeH: Math.max(0, parent.height - height)
    property bool dragging: false
    property real dragX: 0
    property real dragY: 0
    property real grabX: 0
    property real grabY: 0

    readonly property real clockBottom: {
        if (!Prefs.widgetClock) return 56;
        const a = WidgetClock.info(Prefs.clockWidgetStyle).aspect;
        const sz = Prefs.clockWidgetSize;
        const h = a >= 1 ? Math.round(sz / a) : sz;
        return (Prefs.clockWidgetY >= 0 ? Prefs.clockWidgetY * Math.max(0, parent.height - h) : Math.min(56, Math.max(0, parent.height - h))) + h;
    }

    x: dragging ? dragX : (Prefs.glanceX >= 0 ? Prefs.glanceX * freeW : freeW / 2)
    y: dragging ? dragY : (Prefs.glanceY >= 0 ? Prefs.glanceY * freeH : Math.min(clockBottom + 24, freeH))

    scale: dragging ? 1.03 : 1
    Behavior on scale { SpringAnimation { spring: 4; damping: 0.22; epsilon: 0.001 } }

    Column {
        id: content
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Math.round(root.fs * 0.22)

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Prefs.glanceInk === "dark" ? "#ffffff" : "#000000"
            shadowOpacity: Prefs.glanceInk === "dark" ? 0.35 : 0.6
            shadowBlur: 0.8
            shadowVerticalOffset: 2
        }

        Row {
            id: line
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(root.fs * 0.4)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDate(ClockInfo.now, "dddd, MMM d")
                font.family: Theme.fontDisplay
                font.pixelSize: root.fs
                font.weight: Font.Normal
                color: root.ink
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showWeather
                width: Math.max(2, Math.round(root.fs * 0.04))
                height: root.fs * 0.85
                radius: width / 2
                color: Qt.alpha(root.ink, 0.85)
            }

            Row {
                id: weatherRow
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showWeather
                spacing: Math.round(root.fs * 0.2)

                property real pop: 1
                Behavior on pop { SpringAnimation { spring: 5; damping: 0.18; epsilon: 0.001 } }
                Connections {
                    target: Weather
                    function onCodeChanged() { weatherRow.pop = 1.25; Qt.callLater(() => weatherRow.pop = 1); }
                }

                WeatherGlyph {
                    anchors.verticalCenter: parent.verticalCenter
                    size: root.fs * 1.15
                    scale: weatherRow.pop
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(Weather.temp) + Weather.unitSymbol
                    font.family: Theme.fontDisplay
                    font.pixelSize: root.fs
                    font.weight: Font.Normal
                    color: root.ink
                }
            }
        }

        Item {
            id: quoteBox
            visible: root.showQuote
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(Math.max(line.width, 420), Math.max(320, root.fs * 15))
            height: quoteCol.implicitHeight

            property real lift: 0
            Behavior on lift { SpringAnimation { spring: 4; damping: 0.22; epsilon: 0.05 } }
            SequentialAnimation {
                id: drop
                PropertyAction { target: quoteBox; property: "lift"; value: 16 }
                ScriptAction { script: quoteBox.lift = 0 }
            }
            Connections {
                target: Quotes
                function onCurrentChanged() { drop.restart(); }
            }
            opacity: 1 - Math.min(1, Math.abs(lift) / 16)
            transform: Translate { y: -quoteBox.lift }

            Column {
                id: quoteCol
                width: parent.width
                spacing: 3
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "\u201c" + Quotes.text + "\u201d"
                    wrapMode: Text.WordWrap
                    font.family: Theme.fontBody
                    font.pixelSize: Math.max(13, Math.round(root.fs * 0.44))
                    font.italic: true
                    color: Qt.alpha(root.ink, 0.92)
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: Quotes.author !== ""
                    text: "\u2014 " + Quotes.author
                    elide: Text.ElideRight
                    font.family: Theme.fontBody
                    font.pixelSize: Math.max(11, Math.round(root.fs * 0.34))
                    color: Qt.alpha(root.ink, 0.7)
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -10
        radius: Theme.r(20)
        color: "transparent"
        border.width: 1.5
        border.color: Qt.alpha(Theme.primary, 0.55)
        opacity: root.dragging || (!Prefs.glanceLocked && mouse.containsMouse) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        cursorShape: Prefs.glanceLocked ? Qt.PointingHandCursor : (root.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor)

        property bool moved: false
        function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)); }

        onPressed: m => {
            moved = false;
            if (Prefs.glanceLocked) return;
            const p = mapToItem(root.parent, m.x, m.y);
            root.grabX = p.x - root.x;
            root.grabY = p.y - root.y;
            root.dragX = root.x;
            root.dragY = root.y;
            root.dragging = true;
        }
        onPositionChanged: m => {
            if (!root.dragging) return;
            const p = mapToItem(root.parent, m.x, m.y);
            const nx = clamp(p.x - root.grabX, 0, root.freeW);
            const ny = clamp(p.y - root.grabY, 0, root.freeH);
            if (Math.abs(nx - root.dragX) + Math.abs(ny - root.dragY) > 3) moved = true;
            root.dragX = nx;
            root.dragY = ny;
        }
        onReleased: m => {
            if (root.dragging && moved) {
                Prefs.glanceX = root.freeW > 0 ? root.dragX / root.freeW : 0.5;
                Prefs.glanceY = root.freeH > 0 ? root.dragY / root.freeH : 0;
            }
            root.dragging = false;
            if (!moved) {
                const q = mapToItem(quoteBox, m.x, m.y);
                if (root.showQuote && q.x >= 0 && q.x <= quoteBox.width && q.y >= 0 && q.y <= quoteBox.height) Quotes.next();
                else if (root.showWeather) {
                    const w = mapToItem(weatherRow, m.x, m.y);
                    if (w.x >= 0 && w.x <= weatherRow.width && w.y >= 0 && w.y <= weatherRow.height) Weather.refresh();
                }
            }
        }
        onCanceled: root.dragging = false
    }
}
