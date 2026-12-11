import QtQuick
import qs.config
import qs.theme

Item {
    id: root
    property var widget

    readonly property bool flip: Config.barAtBottom
    readonly property real over: widget.ctx ? Math.max(0, (widget.ctx.barH - 40) / 2) : 0
    readonly property real r: Math.min(Theme.r(16), tab.height / 2, tab.width / 2)

    implicitWidth: tab.width
    implicitHeight: 40

    Rectangle {
        id: tab
        anchors.top: root.flip ? undefined : parent.top
        anchors.bottom: root.flip ? parent.bottom : undefined
        anchors.topMargin: -root.over
        anchors.bottomMargin: -root.over
        anchors.horizontalCenter: parent.horizontalCenter
        width: col.implicitWidth + root.widget.s(28)
        height: 40 + root.over - 2

        topLeftRadius: root.flip ? root.r : 0
        topRightRadius: root.flip ? root.r : 0
        bottomLeftRadius: root.flip ? 0 : root.r
        bottomRightRadius: root.flip ? 0 : root.r
        color: Theme.primary

        Behavior on width {
            NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutQuint }
        }

        Column {
            id: col
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.flip ? 1 : root.over + 1
            spacing: -2

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.widget.timeAmPm
                font.family: Theme.fontBody
                font.pixelSize: root.widget.s(15)
                font.weight: Font.Black
                color: Theme.m3onPrimary
            }
            Text {
                visible: root.widget.showDate
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.widget.dateStr
                font.family: Theme.fontBody
                font.pixelSize: root.widget.s(10)
                font.weight: Font.Bold
                color: Qt.alpha(Theme.m3onPrimary, 0.75)
            }
        }
    }
}
