import QtQuick
import QtQuick.Layouts
import qs.components
import qs.modules.settings
import qs.theme

Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property bool isSubPage: false
    property bool scrollable: true
    property int maxWidth: 880
    default property alias content: col.data

    readonly property string heroSubtitle: subtitle !== ""
        ? subtitle
        : (isSubPage ? "" : (PageRegistry.pages[SettingsState.page]?.description ?? ""))

    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.scrollable ? 0 : fixedHero.height + 16
        visible: !root.scrollable

        PageHero {
            id: fixedHero
            width: Math.min(root.maxWidth, root.width - 16)
            x: Math.max(8, (root.width - width) / 2)
            title: root.title
            subtitle: root.heroSubtitle
            showBack: root.isSubPage
        }
    }

    Flickable {
        id: flick
        anchors.top: header.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        clip: true
        interactive: root.scrollable
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: root.scrollable ? col.implicitHeight + 40 : height
        flickableDirection: Flickable.VerticalFlick

        ColumnLayout {
            id: col
            width: Math.min(root.maxWidth, flick.width - 16)
            x: Math.max(8, (flick.width - width) / 2)
            height: root.scrollable ? implicitHeight : flick.height
            spacing: 3

            PageHero {
                visible: root.scrollable
                Layout.fillWidth: true
                Layout.bottomMargin: 18
                title: root.title
                subtitle: root.heroSubtitle
                showBack: root.isSubPage
            }
        }

        Rectangle {
            visible: root.scrollable && flick.contentHeight > flick.height + 1
            x: flick.width - 7
            y: flick.visibleArea.yPosition * flick.height
            width: 4
            height: Math.max(24, flick.visibleArea.heightRatio * flick.height)
            radius: Theme.r(2)
            color: Qt.alpha(Theme.m3onSurfaceVariant, 0.45)
            Behavior on y { NumberAnimation { duration: 60 } }
        }
    }
}
