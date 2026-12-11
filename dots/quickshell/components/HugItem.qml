import QtQuick
import qs.theme

Item {
    id: root
    default property alias content: holder.data
    property bool shown: true
    property int trailing: 8

    property real _w: shown ? holder.childrenRect.width + trailing : 0
    Behavior on _w {
        NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
    }

    implicitWidth: Math.max(0, _w)
    implicitHeight: shown ? Math.max(40, holder.childrenRect.height) : 40
    opacity: shown ? 1 : 0
    clip: true

    Behavior on opacity {
        NumberAnimation { duration: Theme.durFast }
    }

    Item {
        id: holder
        width: childrenRect.width
        height: root.height
    }
}
