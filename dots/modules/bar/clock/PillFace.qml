import QtQuick
import qs.theme

Item {
    id: root
    property var widget

    readonly property color ink: Theme.m3onPrimary

    implicitWidth: pill.width
    implicitHeight: pill.height

    Rectangle {
        id: pill
        anchors.centerIn: parent
        width: content.implicitWidth + root.widget.s(22)
        height: 40
        radius: Theme.pill(height)
        color: Theme.primary

        Behavior on width {
            NumberAnimation { duration: Theme.durSlow; easing.type: Easing.OutQuint }
        }

        Row {
            id: content
            anchors.centerIn: parent
            spacing: root.widget.s(6)

            readonly property int dateBase: Math.round(root.widget.s(11))
            readonly property int timeParity: Math.round(timeInk.tightBoundingRect.height) % 2
            readonly property int dateSize: {
                if (Math.round(dateInkA.tightBoundingRect.height) % 2 === timeParity) return dateBase;
                if (Math.round(dateInkB.tightBoundingRect.height) % 2 === timeParity) return dateBase - 1;
                if (Math.round(dateInkC.tightBoundingRect.height) % 2 === timeParity) return dateBase + 1;
                return dateBase;
            }

            TextMetrics { id: dateInkA; font: Qt.font({ family: Theme.fontBody, pixelSize: content.dateBase, weight: Font.Bold }); text: "0123456789" }
            TextMetrics { id: dateInkB; font: Qt.font({ family: Theme.fontBody, pixelSize: content.dateBase - 1, weight: Font.Bold }); text: "0123456789" }
            TextMetrics { id: dateInkC; font: Qt.font({ family: Theme.fontBody, pixelSize: content.dateBase + 1, weight: Font.Bold }); text: "0123456789" }

            Text {
                id: timeLabel
                y: Math.round(content.height / 2 - timeInk.tightBoundingRect.y - timeInk.tightBoundingRect.height / 2) - baselineOffset
                text: root.widget.timeShort
                font.family: Theme.fontBody
                font.pixelSize: root.widget.s(14)
                font.weight: Font.Black
                color: root.ink
                TextMetrics { id: timeInk; font: timeLabel.font; text: "0123456789" }
            }

            Rectangle {
                visible: root.widget.showDate
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(1, root.widget.s(1.5))
                height: root.widget.s(12)
                radius: width / 2
                color: Qt.alpha(root.ink, 0.35)
            }

            Text {
                id: dateLabel
                visible: root.widget.showDate
                y: Math.round(content.height / 2 - dateInk.tightBoundingRect.y - dateInk.tightBoundingRect.height / 2) - baselineOffset
                text: root.widget.shortDate
                font.family: Theme.fontBody
                font.pixelSize: content.dateSize
                font.weight: Font.Bold
                color: Qt.alpha(root.ink, 0.75)
                TextMetrics { id: dateInk; font: dateLabel.font; text: "0123456789" }
            }
        }
    }
}
