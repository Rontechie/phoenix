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
    title: "Wallpaper Engine"
    isSubPage: true
    scrollable: false

    property string query: ""
    readonly property var items: {
        const q = query.trim().toLowerCase();
        const all = Wallpapers.engineItems;
        return q === "" ? all : all.filter(i => i.title.toLowerCase().indexOf(q) >= 0);
    }

    function isCurrent(it) {
        if (Wallpapers.engineActive) return Wallpapers.engineProject === it.dir;
        return it.type === "video" && it.file !== "" && Wallpapers.path === it.dir + "/" + it.file;
    }
    function needsEngine(it) { return it.type !== "video" || it.file === ""; }

    Field {
        Layout.fillWidth: true
        Layout.bottomMargin: 8
        placeholder: "Search " + Wallpapers.engineItems.length + " projects"
        text: root.query
        onTextChanged: root.query = text
    }

    Rectangle {
        visible: !Wallpapers.engineInstalled
        Layout.fillWidth: true
        Layout.bottomMargin: 8
        implicitHeight: warn.implicitHeight + 24
        radius: Theme.r(18)
        color: Theme.tertiaryContainer

        Body {
            id: warn
            anchors.fill: parent
            anchors.margins: 12
            wrapMode: Text.WordWrap
            font.pixelSize: 13
            color: Theme.m3onTertiaryContainer
            text: "linux-wallpaperengine isn't installed. Video projects still work; scene and web projects need it (AUR: linux-wallpaperengine-git)."
        }
    }

    GridView {
        id: grid
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        readonly property int cols: Math.max(2, Math.floor(width / 200))
        cellWidth: Math.floor(width / cols)
        cellHeight: Math.round(cellWidth * 0.78)
        cacheBuffer: 400
        model: root.items

        delegate: Item {
            id: cell
            required property var modelData
            readonly property bool current: root.isCurrent(modelData)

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
                    source: cell.modelData.preview !== "" ? Wallpapers.toUrl(cell.modelData.preview) : ""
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
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 46
                    radius: Theme.r(22)
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.7) }
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 12
                        text: cell.modelData.title
                        elide: Text.ElideRight
                        font.family: Theme.fontBody
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: "white"
                    }
                }

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 8
                    height: 22
                    width: chip.implicitWidth + 16
                    radius: Theme.r(11)
                    color: Qt.rgba(0, 0, 0, 0.55)
                    Text {
                        id: chip
                        anchors.centerIn: parent
                        text: cell.modelData.type
                        font.family: Theme.fontBody
                        font.pixelSize: 11
                        font.weight: Font.Medium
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
                    onClicked: Wallpapers.applyEngine(cell.modelData)
                }
            }
        }

        Empty {
            visible: root.items.length === 0
            anchors.centerIn: parent
            width: Math.min(parent.width, 420)
            icon: Wallpapers.engineLoading ? "hourglass_empty" : "movie"
            text: Wallpapers.engineLoading ? "Loading…" : "No projects here"
            subtext: Wallpapers.engineFolder
        }
    }
}
