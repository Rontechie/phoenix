import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root
    radius: Theme.radiusMd
    color: Theme.surfaceContainer
    clip: true

    ListView {
        id: list
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            bottom: footer.top
            margins: 8
            bottomMargin: 6
        }
        clip: true
        spacing: 8
        model: ScriptModel {
            values: Notifs.list
            objectProp: "id"
        }
        boundsBehavior: Flickable.StopAtBounds

        add: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durFast }
                NumberAnimation { property: "scale"; from: 0.86; to: 1; duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }
        }
        remove: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; to: 0; duration: 160 }
                NumberAnimation { property: "x"; to: list.width * 0.6; duration: Theme.durMed; easing.type: Easing.InCubic }
            }
        }
        displaced: Transition {
            NumberAnimation { properties: "y"; duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }
        delegate: NotifCard {
            required property var modelData
            item: modelData
            width: ListView.view.width
        }
    }

    Column {
        anchors.centerIn: list
        visible: Notifs.list.length === 0
        spacing: 8
        MaterialIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "notifications_active"
            size: 56
            color: Theme.m3onSurfaceVariant
            opacity: 0.6
        }
        SText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Nothing"
            color: Theme.m3onSurfaceVariant
        }
    }

    RowLayout {
        id: footer
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: 8
        }
        spacing: 6

        PillButton {
            icon: "notifications_paused"
            size: 38
            toggled: Notifs.silent
            onClicked: Notifs.silent = !Notifs.silent
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 38
            radius: Theme.pill(height)
            color: Theme.surfaceContainerHighest
            SText {
                anchors.centerIn: parent
                text: Notifs.list.length + (Notifs.list.length === 1 ? " notification" : " notifications")
                font.pixelSize: 13
                color: Theme.m3onSurfaceVariant
            }
        }
        PillButton {
            icon: "delete_sweep"
            size: 38
            onClicked: Notifs.discardAll()
        }
    }
}
