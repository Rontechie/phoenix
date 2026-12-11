import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services
import qs.theme
import qs.modules.settings
import qs.modules.settings.common

PageBase {
    id: root
    title: "Wallpapers"
    isSubPage: true
    scrollable: false

    Component.onDestruction: Wallpapers.searchQuery = ""

    Field {
        Layout.fillWidth: true
        Layout.bottomMargin: 8
        placeholder: "Search " + Wallpapers.total + " wallpapers"
        text: Wallpapers.searchQuery
        onTextChanged: Wallpapers.searchQuery = text
        onAccepted: Wallpapers.applyFirst()
    }

    GridView {
        id: grid
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        readonly property int cols: Math.max(2, Math.floor(width / 200))
        cellWidth: Math.floor(width / cols)
        cellHeight: Math.round(cellWidth * 0.62)
        cacheBuffer: 400
        model: Wallpapers.entries

        delegate: Item {
            id: cell
            required property var modelData
            readonly property bool current: modelData.path === Wallpapers.path

            width: grid.cellWidth
            height: grid.cellHeight

            Item {
                anchors.fill: parent
                anchors.margins: 5
                scale: tap.pressed ? 0.95 : 1
                Behavior on scale {
                    NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                }

                RoundedImage {
                    anchors.fill: parent
                    radius: cell.current ? Theme.r(12) : Theme.r(22)
                    decodeWidth: 360
                    source: Wallpapers.thumbSource(cell.modelData.path)
                    Behavior on radius {
                        NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: cell.current ? Theme.r(12) : Theme.r(22)
                    color: "transparent"
                    border.width: cell.current ? 3 : 0
                    border.color: Theme.primary
                }
                Rectangle {
                    visible: Wallpapers.isVideoPath(cell.modelData.path)
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 8
                    width: 26
                    height: 26
                    radius: Theme.r(13)
                    color: Qt.rgba(0, 0, 0, 0.55)
                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "play_arrow"
                        size: 18
                        fill: 1
                        color: "white"
                    }
                }
                Rectangle {
                    visible: cell.current
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 8
                    width: 26
                    height: 26
                    radius: Theme.r(13)
                    color: Theme.primary
                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "check"
                        size: 18
                        color: Theme.m3onPrimary
                    }
                }
                MouseArea {
                    id: tap
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Wallpapers.apply(cell.modelData.path)
                }
            }
        }

        Empty {
            visible: Wallpapers.entries.length === 0
            anchors.centerIn: parent
            width: Math.min(parent.width, 420)
            icon: Wallpapers.loading ? "hourglass_empty" : "image_not_supported"
            text: Wallpapers.loading ? "Loading…" : "No wallpapers here"
            subtext: Wallpapers.folder
        }
    }
}
