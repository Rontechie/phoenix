import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs.config
import qs.theme

Item {
    id: root
    property int size: 32
    property real rTL: -1
    property real rTR: -1
    property real rBL: -1
    property real rBR: -1
    readonly property real cTL: rTL >= 0 ? Math.min(rTL, size / 2) : size / 2
    readonly property real cTR: rTR >= 0 ? Math.min(rTR, size / 2) : size / 2
    readonly property real cBL: rBL >= 0 ? Math.min(rBL, size / 2) : size / 2
    readonly property real cBR: rBR >= 0 ? Math.min(rBR, size / 2) : size / 2
    signal clicked()

    implicitWidth: size
    implicitHeight: size

    readonly property string imagePath: {
        const p = Prefs.launcherIcon.trim();
        if (p === "") return "";
        return p.startsWith("~") ? Quickshell.env("HOME") + p.slice(1) : p;
    }
    readonly property bool custom: imagePath !== "" && pic.status !== Image.Error
    readonly property bool fill: Prefs.launcherIconFill
    readonly property int inner: size - 2 * Math.round(size * 0.19)

    function hash(str) {
        let h = 5381;
        for (let i = 0; i < str.length; i++) h = ((h * 33) ^ str.charCodeAt(i)) >>> 0;
        return h.toString(16);
    }
    readonly property string trimmedPath: imagePath !== ""
        ? Quickshell.env("HOME") + "/.cache/phoenix/launcher-icon-" + hash(imagePath) + ".png" : ""
    property bool trimmedReady: false
    function retrim() {
        trimmedReady = false;
        if (imagePath === "") return;
        trimProc.running = false;
        trimProc.running = true;
    }
    onImagePathChanged: retrim()
    Component.onCompleted: retrim()

    Process {
        id: trimProc
        command: ["sh", "-c",
            "m=$(command -v magick || command -v convert) || exit 1; "
            + "[ -f \"$2\" ] && [ \"$2\" -nt \"$1\" ] && exit 0; "
            + "mkdir -p \"$(dirname \"$2\")\" || exit 1; t=\"$2.$$.png\"; "
            + "\"$m\" -background none -density 384 \"$1[0]\" -auto-orient -fuzz 2% -trim +repage \"$t\" "
            + "&& mv -f \"$t\" \"$2\" || { rm -f \"$t\"; exit 1; }",
            "sh", root.imagePath, root.trimmedPath]
        onExited: code => root.trimmedReady = code === 0
    }

    Item {
        id: disc
        anchors.fill: parent
        scale: mouse.pressed ? 0.9 : 1
        Behavior on scale {
            NumberAnimation { duration: Theme.durMed; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }

        Rectangle {
            anchors.fill: parent
            topLeftRadius: root.cTL
            topRightRadius: root.cTR
            bottomLeftRadius: root.cBL
            bottomRightRadius: root.cBR
            visible: !root.custom || !root.fill
            color: Theme.secondaryContainer
            MaterialIcon {
                anchors.centerIn: parent
                visible: !root.custom
                text: "apps"
                size: Math.round(root.size * 0.69)
                color: Theme.m3onSecondaryContainer
            }
        }

        Item {
            anchors.fill: parent
            visible: root.custom
            clip: true
            layer.enabled: root.custom
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: circleMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
            Image {
                id: pic
                anchors.centerIn: parent
                width: root.fill ? parent.width : root.inner
                height: width
                source: root.imagePath === "" ? ""
                    : "file://" + (!root.fill && root.trimmedReady ? root.trimmedPath : root.imagePath)
                onStatusChanged: if (status === Image.Error && root.trimmedReady && !root.fill) root.trimmedReady = false
                cache: false
                fillMode: root.fill ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                sourceSize: Qt.size(width * 3, height * 3)
                asynchronous: true
                smooth: true
                mipmap: true
            }
        }
        Item {
            id: circleMask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                topLeftRadius: root.cTL
                topRightRadius: root.cTR
                bottomLeftRadius: root.cBL
                bottomRightRadius: root.cBR
                color: "black"
            }
        }

        Rectangle {
            anchors.fill: parent
            topLeftRadius: root.cTL
            topRightRadius: root.cTR
            bottomLeftRadius: root.cBL
            bottomRightRadius: root.cBR
            color: mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.hover : "transparent")
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
