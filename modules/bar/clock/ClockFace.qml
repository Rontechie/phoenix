import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme

Item {
    id: root

    property var ctx
    readonly property string style: BarPrefs.clockStyle
    readonly property bool showDate: Prefs.clockShowDate

    readonly property string time: ClockInfo.time
    readonly property string timeAmPm: ClockInfo.timeWithAmPm
    readonly property string timeShort: ClockInfo.hours + ":" + ClockInfo.minutes + (ClockInfo.ampm !== "" ? " " + ClockInfo.ampm : "")
    readonly property string hourStr: ClockInfo.hours
    readonly property string minuteStr: ClockInfo.minutes
    readonly property string secondStr: ClockInfo.seconds
    readonly property string ampmStr: ClockInfo.ampm
    readonly property string dayStr: ClockInfo.day
    readonly property string monthStr: ClockInfo.monthShort
    readonly property string weekdayStr: ClockInfo.weekdayShort
    readonly property string shortDate: ClockInfo.shortDate
    readonly property string fullDateStr: ClockInfo.fullDate

    property int typeInIndex: 0
    readonly property string dateStr: fullDateStr.substring(0, typeInIndex)
    onFullDateStrChanged: if (typeInIndex > fullDateStr.length) typeInIndex = fullDateStr.length
    Timer {
        interval: 30
        running: root.typeInIndex < root.fullDateStr.length
        repeat: true
        onTriggered: root.typeInIndex += 1
    }

    function s(v) { return v * Prefs.clockScale * Prefs.barFontScale; }

    readonly property bool framed: style !== "pill" && style !== "notch"
    implicitWidth: box.width
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    Segment {
        id: box
        anchors.verticalCenter: parent.verticalCenter
        pad: root.framed ? 14 : 0
        filled: root.framed && (Prefs.barSegments || Prefs.barCapsules)

        Loader {
            id: loader
            Layout.alignment: Qt.AlignVCenter
            sourceComponent: {
                switch (root.style) {
                case "badge": return badge;
                case "material": return material;
                case "pill": return pill;
                case "notch": return notchFace;
                default: return classic;
                }
            }
        }
    }

    Component { id: classic; ClassicFace { widget: root } }
    Component { id: badge; BadgeFace { widget: root } }
    Component { id: material; MaterialFace { widget: root } }
    Component { id: pill; PillFace { widget: root } }
    Component { id: notchFace; NotchFace { widget: root } }

    MouseArea {
        anchors.fill: parent
        z: 10
        enabled: Prefs.dashOnClick
        cursorShape: Qt.PointingHandCursor
        onClicked: DashboardState.toggle()
    }
}
