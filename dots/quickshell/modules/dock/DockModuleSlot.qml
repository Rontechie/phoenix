import QtQuick

Item {
    id: slot

    required property string modelData
    required property var moduleMap
    required property real dockScale
    required property real iconSize

    visible: loader.item && loader.item.wanted !== undefined ? loader.item.wanted : true

    width: loader.item ? Math.max(loader.item.implicitWidth, loader.item.width) : iconSize * dockScale
    height: Math.max((iconSize + 8) * dockScale, loader.item ? Math.max(loader.item.implicitHeight, loader.item.height) : 0)

    Loader {
        id: loader
        active: true
        sourceComponent: slot.moduleMap[slot.modelData] || null
        anchors.centerIn: parent
    }
}
