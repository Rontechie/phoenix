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
    isSubPage: true
    scrollable: false
    title: SettingsState.pickTarget === "fontDisplay" ? "Display font" : "Body font"

    readonly property string current: SettingsState.pickTarget === "fontDisplay" ? Prefs.fontDisplay : Prefs.fontBody
    readonly property string query: search.text.trim().toLowerCase()
    readonly property var families: Qt.fontFamilies().filter(f => query === "" || f.toLowerCase().indexOf(query) >= 0)

    function choose(name: string): void {
        if (SettingsState.pickTarget === "fontDisplay") Prefs.fontDisplay = name;
        else Prefs.fontBody = name;
    }

    Field {
        id: search
        Layout.fillWidth: true
        Layout.bottomMargin: 8
        placeholder: "Search " + Qt.fontFamilies().length + " installed fonts"
        onAccepted: v => { if (root.families.length > 0) root.choose(root.families[0]); }
    }

    ListView {
        id: view
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 3
        boundsBehavior: Flickable.StopAtBounds
        model: root.families
        cacheBuffer: 400

        delegate: RowBase {
            id: item
            required property string modelData
            required property int index
            width: view.width
            first: index === 0
            last: index === root.families.length - 1
            clickable: true
            selected: modelData === root.current
            text: modelData
            onClicked: root.choose(modelData)

            Body {
                anchors.verticalCenter: parent.verticalCenter
                text: "Aa 123"
                font.family: item.modelData
                font.pixelSize: 18
                color: Theme.m3onSurfaceVariant
            }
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

        Empty {
            visible: root.families.length === 0
            anchors.centerIn: parent
            width: Math.min(parent.width, 360)
            icon: "search_off"
            text: "No fonts found"
        }
    }
}
