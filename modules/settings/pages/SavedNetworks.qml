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
    title: "Saved networks"
    isSubPage: true

    Component.onCompleted: { Net.watching++; Net.refresh(); }
    Component.onDestruction: Net.watching--

    Banner { text: Net.error }

    Repeater {
        id: list
        model: Net.savedWifi

        RowBase {
            required property var modelData
            required property int index
            first: index === 0
            last: index === list.count - 1
            icon: "wifi"
            text: modelData.name
            subtext: modelData.device !== "" ? "Connected" : "Saved"
            selected: modelData.device !== ""

            PillButton {
                icon: "delete"
                size: 40
                onClicked: Net.forget(modelData.name)
            }
        }
    }

    Empty {
        visible: list.count === 0
        icon: "bookmark_border"
        text: "No saved networks"
    }
}
