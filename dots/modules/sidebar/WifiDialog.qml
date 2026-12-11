import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.theme

SideDialog {
    id: root
    title: "Wi-Fi"

    property string asking: ""      

    function signalIcon(s: int): string {
        return s > 75 ? "signal_wifi_4_bar" : s > 50 ? "network_wifi_3_bar" : s > 25 ? "network_wifi_2_bar" : "network_wifi_1_bar";
    }

    Component.onCompleted: Net.rescan()

    SwitchRow {
        Layout.fillWidth: true
        label: "Wi-Fi"
        hint: Net.busy ? "Working…" : (Net.error !== "" ? Net.error : (Net.scanning ? "Scanning…" : ""))
        checked: Net.wifiEnabled
        onToggled: value => Net.setWifi(value)
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(80, Math.min(320, contentHeight))
        clip: true
        spacing: 4
        visible: Net.wifiEnabled
        model: Net.networks
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: row
            required property var modelData
            readonly property bool asking: root.asking === modelData.ssid
            width: ListView.view.width
            height: asking ? 112 : 56
            radius: Theme.r(16)
            color: modelData.active ? Theme.secondaryContainer : Theme.surfaceContainerHighest
            clip: true
            Behavior on height {
                NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
            }

            Item {
                id: top
                width: parent.width
                height: 56
                Rectangle {
                    anchors.fill: parent
                    radius: row.radius
                    color: mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.hover : "transparent")
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 12
                    MaterialIcon {
                        text: root.signalIcon(row.modelData.signal)
                        size: 24
                        color: row.modelData.active ? Theme.m3onSecondaryContainer : Theme.m3onSurfaceVariant
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        SText {
                            Layout.fillWidth: true
                            text: row.modelData.ssid
                            elide: Text.ElideRight
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: row.modelData.active ? Theme.m3onSecondaryContainer : Theme.m3onSurface
                        }
                        SText {
                            visible: row.modelData.active || Net.isSaved(row.modelData.ssid)
                            text: row.modelData.active ? "Connected" : "Saved"
                            font.pixelSize: 11
                            color: Theme.m3onSurfaceVariant
                        }
                    }
                    MaterialIcon {
                        visible: Net.isSecured(row.modelData)
                        text: "lock"
                        size: 18
                        color: Theme.m3onSurfaceVariant
                    }
                    PillButton {
                        visible: row.modelData.active
                        icon: "link_off"
                        size: 32
                        onClicked: Net.disconnectWifi()
                    }
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    anchors.rightMargin: row.modelData.active ? 52 : 0
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const n = row.modelData;
                        if (n.active) return;
                        if (Net.isSecured(n) && !Net.isSaved(n.ssid)) {
                            root.asking = row.asking ? "" : n.ssid;
                            if (root.asking !== "") pw.forceActiveFocus();
                        } else {
                            Net.connect(n.ssid, "");
                        }
                    }
                }
            }

            Rectangle {
                y: 56
                x: 14
                width: parent.width - 28
                height: 40
                radius: Theme.pill(height)
                color: Theme.surfaceContainerHigh
                border.width: pw.activeFocus ? 2 : 0
                border.color: Theme.primary
                visible: row.asking

                TextInput {
                    id: pw
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 48
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    font.family: Theme.fontBody
                    font.pixelSize: 14
                    color: Theme.m3onSurface
                    clip: true
                    onAccepted: {
                        Net.connect(row.modelData.ssid, text);
                        text = "";
                        root.asking = "";
                    }
                    SText {
                        visible: pw.text === ""
                        text: "Password"
                        color: Theme.m3onSurfaceVariant
                    }
                }
                PillButton {
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "arrow_forward"
                    size: 32
                    toggled: true
                    onClicked: pw.accepted()
                }
            }
        }
        SText {
            anchors.centerIn: parent
            visible: list.count === 0
            text: Net.scanning ? "Scanning…" : "No networks in range"
            color: Theme.m3onSurfaceVariant
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: Net.wifiEnabled
        PillButton {
            icon: "refresh"
            label: "Scan again"
            size: 36
            onClicked: Net.rescan()
        }
    }
}
