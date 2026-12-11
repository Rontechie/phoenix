pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services
import qs.theme

ColumnLayout {
    id: root

    property string subtextMode: "comment"      
    signal chosen(var app)

    spacing: 10
    Layout.fillWidth: true
    Layout.fillHeight: true

    readonly property string query: search.text.trim().toLowerCase()
    readonly property var apps: Apps.sortedApps().filter(a =>
        query === "" || a.name.toLowerCase().indexOf(query) >= 0 || (a.genericName || "").toLowerCase().indexOf(query) >= 0)

    Field {
        id: search
        Layout.fillWidth: true
        placeholder: "Search apps"
    }

    ListView {
        id: view
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 3
        boundsBehavior: Flickable.StopAtBounds
        model: root.apps
        cacheBuffer: 600

        delegate: RowBase {
            id: row
            required property var modelData
            required property int index

            width: view.width
            first: index === 0
            last: index === root.apps.length - 1
            clickable: true
            iconSource: modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""
            icon: "apps"
            text: modelData.name
            subtext: root.subtextMode === "command" ? Apps.commandOf(modelData) : (modelData.comment || modelData.genericName || "")
            wrapSubtext: false
            onClicked: root.chosen(modelData)
        }

        Rectangle {
            visible: view.contentHeight > view.height + 1
            x: view.width - 6
            y: view.visibleArea.yPosition * view.height
            width: 4
            height: Math.max(24, view.visibleArea.heightRatio * view.height)
            radius: Theme.r(2)
            color: Qt.alpha(Theme.m3onSurfaceVariant, 0.45)
        }
    }

    Empty {
        visible: root.apps.length === 0
        icon: "search_off"
        text: "No apps found"
    }
}
