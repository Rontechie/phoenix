import QtQuick
import QtQuick.Layouts
import qs.components
import qs.modules.settings
import qs.theme

Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    property bool showBack: false

    readonly property var section: PageRegistry.pages[SettingsState.page] ?? ({ icon: "settings", shape: "Circle" })

    implicitHeight: 148
    radius: Theme.radiusXl
    color: Theme.surfaceContainer

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 32
        anchors.rightMargin: 28
        anchors.topMargin: 16
        anchors.bottomMargin: 16
        spacing: 24

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 14

                PillButton {
                    visible: root.showBack
                    icon: "arrow_back"
                    size: 44
                    Layout.alignment: Qt.AlignVCenter
                    onClicked: SettingsState.pop()
                }
                Body {
                    Layout.fillWidth: true
                    text: root.title
                    font.family: Theme.fontDisplay
                    font.pixelSize: 42
                    font.weight: Font.Normal
                }
            }
            Body {
                Layout.fillWidth: true
                visible: root.subtitle !== ""
                text: root.subtitle
                font.pixelSize: 16
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                color: Theme.m3onSurfaceVariant
            }
        }

        Item {
            Layout.preferredWidth: 104
            Layout.preferredHeight: 104
            Layout.alignment: Qt.AlignVCenter

            MaterialShape {
                anchors.centerIn: parent
                implicitSize: 104
                shape: root.section.shape
                color: Theme.primary
            }
            MaterialIcon {
                anchors.centerIn: parent
                text: root.section.icon
                size: 44
                fill: 1
                color: Theme.m3onPrimary
            }
        }
    }
}
