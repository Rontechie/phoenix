import QtQuick
import qs.theme

Item {
    id: root
    property var widget

    readonly property string timeStr: widget.time
    readonly property string dateStr: {
        const d = widget.dateStr;
        if (d && d !== "") return d.toUpperCase();
        return (widget.dayStr + " " + widget.monthStr).toUpperCase();
    }
    readonly property real dotSize: widget.s(2.2)
    readonly property real dotSpacing: widget.s(1.1)

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: root.widget.s(8.5)

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.widget.s(2.5)

            Repeater {
                model: root.timeStr.length
                DotChar {
                    required property int index
                    readonly property int colonIndex: root.timeStr.indexOf(":")
                    dotSize: root.dotSize
                    dotSpacing: root.dotSpacing
                    character: root.timeStr.charAt(index)
                    activeColor: character === ":"
                        ? Theme.m3onSurfaceVariant
                        : (colonIndex === -1 || index < colonIndex ? Theme.primary : Theme.m3onSurface)
                }
            }
        }

        Grid {
            visible: root.widget.showDate
            columns: 1
            rows: 5
            spacing: root.dotSpacing
            anchors.verticalCenter: parent.verticalCenter

            Repeater {
                model: 5
                Rectangle {
                    required property int index
                    width: root.dotSize
                    height: root.dotSize
                    radius: width / 2
                    color: (index === 1 || index === 3) ? Qt.alpha(Theme.outlineVariant, 0.8) : Qt.alpha(Theme.outlineVariant, 0.15)
                }
            }
        }

        Row {
            visible: root.widget.showDate
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.widget.s(2.5)

            Repeater {
                model: root.dateStr.length
                DotChar {
                    required property int index
                    dotSize: root.dotSize
                    dotSpacing: root.dotSpacing
                    character: root.dateStr.charAt(index)
                    activeColor: /[0-9]/.test(character) ? Theme.tertiary
                        : (/[.\-\/,]/.test(character) ? Theme.outlineVariant : Theme.m3onSurfaceVariant)
                }
            }
        }
    }
}
