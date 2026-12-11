import QtQuick
import qs.components
import qs.theme

Item {
    id: root
    property string symbol: ""
    property real dockScale: 1
    property real size: 32
    property bool toggled: false
    signal clicked()

    implicitWidth: size * dockScale
    implicitHeight: size * dockScale
    scale: mouse.pressed ? 0.9 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }

    MaterialShape {
        implicitSize: root.width
        shape: root.toggled ? "Cookie9Sided" : mouse.containsMouse ? "Cookie6Sided" : "Circle"
        color: mouse.containsMouse || root.toggled ? Theme.primary : Theme.secondaryContainer
        rotation: root.toggled ? 90 : 0
        Behavior on rotation { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutBack } }
    }
    MaterialIcon {
        anchors.centerIn: parent
        text: root.symbol
        size: root.width * 0.52
        color: mouse.containsMouse || root.toggled ? Theme.m3onPrimary : Theme.m3onSecondaryContainer
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
