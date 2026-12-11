import QtQuick
import qs.components
import qs.services

Item {
    id: root
    property real size: 40
    property string kind: Weather.kind

    implicitWidth: size
    implicitHeight: size

    readonly property color cloudColor: "#E8EBF0"
    readonly property color sunColor: "#FFC83D"
    readonly property color dropColor: "#3FD2F2"

    MaterialIcon {
        renderType: Text.CurveRendering
        visible: root.kind === "clear"
        anchors.centerIn: parent
        text: "sunny"; fill: 1; size: root.size; color: root.sunColor
    }
    MaterialIcon {
        renderType: Text.CurveRendering
        visible: root.kind === "night"
        anchors.centerIn: parent
        text: "bedtime"; fill: 1; size: root.size * 0.9; color: "#C9D1FF"
    }

    MaterialIcon {
        renderType: Text.CurveRendering
        visible: root.kind === "partly" || root.kind === "partlyNight"
        x: root.size * 0.38; y: -root.size * 0.04
        text: root.kind === "partly" ? "sunny" : "bedtime"
        fill: 1; size: root.size * 0.68
        color: root.kind === "partly" ? root.sunColor : "#C9D1FF"
    }

    MaterialIcon {
        renderType: Text.CurveRendering
        visible: ["partly", "partlyNight", "cloud", "rain", "snow", "storm"].indexOf(root.kind) >= 0
        x: (root.kind === "partly" || root.kind === "partlyNight") ? -root.size * 0.06 : (root.size - width) / 2
        y: root.kind === "cloud" ? (root.size - height) / 2
            : (root.kind === "partly" || root.kind === "partlyNight") ? root.size * 0.18 : -root.size * 0.1
        text: "cloud"; fill: 1
        size: (root.kind === "partly" || root.kind === "partlyNight") ? root.size * 0.86 : root.size
        color: root.kind === "storm" ? "#C3C8D2" : root.cloudColor
    }

    MaterialIcon {
        renderType: Text.CurveRendering
        visible: root.kind === "fog"
        anchors.centerIn: parent
        text: "foggy"; fill: 1; size: root.size; color: "#D5DAE0"
    }

    Repeater {
        model: root.kind === "rain" ? 2 : 0
        MaterialIcon {
            renderType: Text.CurveRendering
            required property int index
            x: root.size * (0.24 + index * 0.3)
            y: root.size * (0.6 + index * 0.1)
            text: "water_drop"; fill: 1; size: root.size * 0.34; color: root.dropColor
        }
    }
    Repeater {
        model: root.kind === "snow" ? 2 : 0
        MaterialIcon {
            renderType: Text.CurveRendering
            required property int index
            x: root.size * (0.22 + index * 0.32)
            y: root.size * (0.58 + index * 0.1)
            text: "ac_unit"; fill: 1; size: root.size * 0.32; color: "#CFEFFF"
        }
    }
    MaterialIcon {
        renderType: Text.CurveRendering
        visible: root.kind === "storm"
        x: (root.size - width) / 2
        y: root.size * 0.5
        text: "bolt"; fill: 1; size: root.size * 0.5; color: root.sunColor
    }
}
