import QtQuick
import QtQuick.Layouts
import qs.components
import qs.theme

Rectangle {
    id: root

    property bool first: false
    property bool last: false
    property string icon: ""
    property string iconSource: ""          
    property bool iconFill: false
    property string text: ""
    property string subtext: ""
    property bool clickable: false
    property bool disabled: false
    property bool selected: false
    property bool wrapSubtext: true
    default property alias trailing: trail.data
    property alias below: belowCol.data
    property bool showBelow: true

    signal clicked()

    readonly property bool pressed: clickable && mouse.pressed
    readonly property real rOut: Theme.r(24)
    readonly property real rIn: Theme.r(6)

    Layout.fillWidth: true
    implicitHeight: Math.max(64, col.implicitHeight + 24)
    color: selected ? Theme.secondaryContainer : Theme.surfaceContainerHigh
    opacity: disabled ? 0.45 : 1

    topLeftRadius: pressed ? Theme.r(14) : (first ? rOut : rIn)
    topRightRadius: pressed ? Theme.r(14) : (first ? rOut : rIn)
    bottomLeftRadius: pressed ? Theme.r(14) : (last ? rOut : rIn)
    bottomRightRadius: pressed ? Theme.r(14) : (last ? rOut : rIn)

    component Spatial: NumberAnimation {
        duration: Theme.durMed
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.spatial
    }
    Behavior on topLeftRadius { Spatial {} }
    Behavior on topRightRadius { Spatial {} }
    Behavior on bottomLeftRadius { Spatial {} }
    Behavior on bottomRightRadius { Spatial {} }
    Behavior on color { ColorAnimation { duration: Theme.durFast } }
    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: root.pressed ? Theme.pressed : (root.clickable && mouse.containsMouse ? Theme.hover : "transparent")
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.clickable && !root.disabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 12
        anchors.bottomMargin: 12
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            Rectangle {
                visible: root.icon !== "" || root.iconSource !== ""
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                Layout.alignment: Qt.AlignVCenter
                radius: Theme.pill(width)
                color: root.selected ? Theme.primary : Theme.secondaryContainer

                Image {
                    anchors.centerIn: parent
                    visible: root.iconSource !== ""
                    width: 26
                    height: 26
                    sourceSize: Qt.size(52, 52)
                    source: root.iconSource
                    asynchronous: true
                }
                MaterialIcon {
                    anchors.centerIn: parent
                    visible: root.iconSource === ""
                    text: root.icon
                    size: 22
                    fill: root.iconFill || root.selected ? 1 : 0
                    color: root.selected ? Theme.m3onPrimary : Theme.m3onSecondaryContainer
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 2

                Body {
                    Layout.fillWidth: true
                    visible: root.text !== ""
                    text: root.text
                    font.weight: Font.Medium
                    color: root.selected ? Theme.m3onSecondaryContainer : Theme.m3onSurface
                }
                Body {
                    Layout.fillWidth: true
                    visible: root.subtext !== ""
                    text: root.subtext
                    font.pixelSize: 12
                    wrapMode: root.wrapSubtext ? Text.WordWrap : Text.NoWrap
                    elide: root.wrapSubtext ? Text.ElideNone : Text.ElideRight
                    color: Theme.m3onSurfaceVariant
                }
            }

            Row {
                id: trail
                Layout.alignment: Qt.AlignVCenter
                spacing: 8
            }
        }

        ColumnLayout {
            id: belowCol
            Layout.fillWidth: true
            visible: root.showBelow && children.length > 0
            spacing: 8
        }
    }
}
