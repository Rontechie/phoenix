pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.modules.settings
import qs.modules.settings.common
import qs.theme

Scope {
    LazyLoader {
        active: SettingsState.open

        FloatingWindow {
            id: win
            title: "Phoenix settings"
            color: Theme.surface
            implicitWidth: 1040
            implicitHeight: 768
            minimumSize: Qt.size(640, 480)

            onVisibleChanged: if (!visible) SettingsState.open = false

            Item {
                id: shell
                anchors.fill: parent
                focus: true

                property bool searching: false
                property string query: ""

                readonly property var matches: {
                    const byLabel = [];
                    const other = [];
                    PageRegistry.pages.forEach((pg, i) => {
                        if (shell.query === "") {
                            byLabel.push({ page: pg, index: i });
                        } else if (pg.label.toLowerCase().indexOf(shell.query) >= 0) {
                            byLabel.push({ page: pg, index: i });
                        } else if ((pg.description + " " + pg.category).toLowerCase().indexOf(shell.query) >= 0) {
                            other.push({ page: pg, index: i });
                        }
                    });
                    return byLabel.concat(other);
                }

                function openSearch(): void {
                    query = "";
                    searchField.text = "";
                    searching = true;
                    Qt.callLater(() => searchField.focusField());
                }
                function closeSearch(): void {
                    searching = false;
                    shell.forceActiveFocus();
                }
                function pick(idx: int): void {
                    SettingsState.go(idx);
                    closeSearch();
                }

                Keys.onEscapePressed: {
                    if (shell.searching) shell.closeSearch();
                    else if (SettingsState.stack.length > 0) SettingsState.pop();
                    else SettingsState.open = false;
                }

                Rectangle {
                    id: rail
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    width: 96
                    color: Theme.surfaceContainer

                    RailButton {
                        id: searchButton
                        anchors.top: parent.top
                        anchors.topMargin: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                        icon: "search"
                        onClicked: shell.openSearch()
                    }

                    Flickable {
                        id: railList
                        anchors.top: searchButton.bottom
                        anchors.topMargin: 10
                        anchors.bottom: closeButton.top
                        anchors.bottomMargin: 4
                        anchors.left: parent.left
                        anchors.right: parent.right
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        contentHeight: railCol.implicitHeight

                        function reveal(): void {
                            const top = SettingsState.page * 60;
                            if (top < contentY) contentY = top;
                            else if (top + 60 > contentY + height) contentY = top + 60 - height;
                        }
                        Connections {
                            target: SettingsState
                            function onPageChanged(): void { railList.reveal(); }
                        }

                        Column {
                            id: railCol
                            width: railList.width

                            Repeater {
                                model: PageRegistry.pages.filter(pg => !pg.parent)

                                RailItem {
                                    required property var modelData
                                    required property int index

                                    width: railCol.width
                                    icon: modelData.icon
                                    text: modelData.rail
                                    selected: index === SettingsState.page
                                    onClicked: SettingsState.go(index)
                                }
                            }
                        }
                    }

                    RailButton {
                        id: closeButton
                        outlined: true
                        icon: "close"
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 16
                        anchors.horizontalCenter: parent.horizontalCenter
                        onClicked: SettingsState.open = false
                    }
                }

                Item {
                    id: stage
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: rail.right
                    anchors.right: parent.right
                    anchors.leftMargin: 20
                    anchors.rightMargin: 24
                    anchors.topMargin: 16
                    anchors.bottomMargin: 12
                    clip: true

                    Loader {
                        id: pageLoader
                        width: stage.width
                        height: stage.height
                        source: SettingsState.currentFile
                        onLoaded: enter.restart()
                    }

                    ParallelAnimation {
                        id: enter
                        NumberAnimation {
                            target: pageLoader
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: Theme.durSlow
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.effects
                        }
                        NumberAnimation {
                            target: pageLoader
                            property: "y"
                            from: 22
                            to: 0
                            duration: Theme.durSlow
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.spatial
                        }
                    }
                }

                Item {
                    id: searchLayer
                    anchors.fill: parent
                    z: 10
                    opacity: shell.searching ? 1 : 0
                    visible: opacity > 0

                    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

                    Rectangle {
                        anchors.fill: parent
                        color: Qt.alpha("black", 0.5)

                        MouseArea {
                            anchors.fill: parent
                            onClicked: shell.closeSearch()
                        }
                    }

                    Rectangle {
                        id: card
                        width: Math.min(580, searchLayer.width - 64)
                        x: Math.round((searchLayer.width - width) / 2)
                        y: shell.searching ? 40 : 24
                        height: Math.min(searchLayer.height - 80, cardCol.implicitHeight + 32)
                        radius: Theme.r(32)
                        color: Theme.surfaceContainerLow

                        Behavior on y {
                            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
                        }

                        MouseArea { anchors.fill: parent }

                        ColumnLayout {
                            id: cardCol
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Field {
                                id: searchField
                                Layout.fillWidth: true
                                implicitHeight: 52
                                radius: height / 2
                                icon: "search"
                                placeholder: "Search settings"
                                placeholderWhenFocused: true
                                onTextChanged: shell.query = text.trim().toLowerCase()
                                onAccepted: {
                                    const first = shell.matches[0];
                                    if (first) shell.pick(first.index);
                                }
                            }

                            Flickable {
                                id: results
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.preferredHeight: resultsCol.implicitHeight
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds
                                contentHeight: resultsCol.implicitHeight

                                ColumnLayout {
                                    id: resultsCol
                                    width: results.width
                                    spacing: 3

                                    Body {
                                        Layout.fillWidth: true
                                        Layout.topMargin: 8
                                        Layout.bottomMargin: 8
                                        visible: shell.matches.length === 0
                                        horizontalAlignment: Text.AlignHCenter
                                        text: "No settings match “" + searchField.text.trim() + "”"
                                        color: Theme.m3onSurfaceVariant
                                    }

                                    Repeater {
                                        model: shell.matches

                                        RowBase {
                                            id: hit
                                            required property var modelData
                                            required property int index

                                            first: index === 0
                                            last: index === shell.matches.length - 1
                                            clickable: true
                                            selected: modelData.page.parent
                                                ? SettingsState.stack[0] === modelData.page.file
                                                : modelData.index === SettingsState.page
                                            icon: modelData.page.icon
                                            text: modelData.page.label
                                            subtext: modelData.page.description
                                            wrapSubtext: false
                                            color: selected ? Theme.secondaryContainer : Theme.surfaceContainerHigh
                                            onClicked: shell.pick(modelData.index)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    IpcHandler {
        target: "settings"

        function toggle(): void { SettingsState.toggle(); }
        function open(): void { SettingsState.open = true; }
        function close(): void { SettingsState.open = false; }
        function page(key: string): void { SettingsState.goTo(key); }
    }
}
