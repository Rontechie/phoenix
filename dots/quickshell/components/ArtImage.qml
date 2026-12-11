import QtQuick
import qs.theme
import QtQuick.Effects

Item {
    id: root
    property url source
    property real radius: Theme.r(20)
    property int fillMode: Image.PreserveAspectCrop
    property int decodeWidth: 640
    readonly property int status: img.status

    Image {
        id: img
        anchors.fill: parent
        source: root.source
        fillMode: root.fillMode
        asynchronous: true
        sourceSize.width: root.decodeWidth
        visible: false
    }

    Rectangle {
        id: mask
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: img
        maskEnabled: true
        maskSource: mask
        opacity: img.status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }
}
