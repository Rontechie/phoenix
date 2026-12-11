import QtQuick
import QtQuick.Layouts
import qs.theme

Item {
    id: root
    property string icon: ""
    property string label: ""
    property bool toggled: false
    property int size: 44
    property real rTL: -1
    property real rTR: -1
    property real rBL: -1
    property real rBR: -1
    signal clicked()

    implicitHeight: size
    implicitWidth: Math.max(size, content.implicitWidth + 28)

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: mouse.pressed ? Theme.radiusSm : Theme.pill(height)
        topLeftRadius: mouse.pressed || root.rTL < 0 ? radius : root.rTL
        topRightRadius: mouse.pressed || root.rTR < 0 ? radius : root.rTR
        bottomLeftRadius: mouse.pressed || root.rBL < 0 ? radius : root.rBL
        bottomRightRadius: mouse.pressed || root.rBR < 0 ? radius : root.rBR
        scale: mouse.pressed ? 0.93 : 1
        color: root.toggled ? Theme.primary : Theme.secondaryContainer

        Behavior on radius {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        Behavior on topLeftRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on topRightRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on bottomLeftRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on bottomRightRadius { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on scale {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        Behavior on color {
            ColorAnimation { duration: Theme.durFast }
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            topLeftRadius: parent.topLeftRadius
            topRightRadius: parent.topRightRadius
            bottomLeftRadius: parent.bottomLeftRadius
            bottomRightRadius: parent.bottomRightRadius
            color: mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.hover : "transparent")
        }
    }

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: 8

        MaterialIcon {
            visible: root.icon !== ""
            text: root.icon
            size: 22
            fill: root.toggled ? 1 : 0
            color: root.toggled ? Theme.m3onPrimary : Theme.m3onSecondaryContainer
            Layout.alignment: Qt.AlignVCenter
        }
        Text {
            visible: root.label !== ""
            text: root.label
            font.family: Theme.fontBody
            font.pixelSize: 14
            font.weight: Font.Medium
            color: root.toggled ? Theme.m3onPrimary : Theme.m3onSecondaryContainer
            Layout.alignment: Qt.AlignVCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
