pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        visible: !Wallpapers.engineRunning
        color: Theme.background
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "phoenix-wallpaper"

        readonly property int pxW: Math.round(width * modelData.devicePixelRatio)
        readonly property int pxH: Math.round(height * modelData.devicePixelRatio)

        Item {
            id: stage
            anchors.fill: parent
            visible: Prefs.wallpaperEnabled

            property Item front: layerA
            property Item back: layerB
            property string wanted: ""
            property bool revealing: false
            readonly property string src: Wallpapers.url

            onSrcChanged: request(src)
            Component.onCompleted: request(src)

            function request(u) {
                if (u === "") return;
                if (revealing) finish();
                wanted = u;
                back.source = u;
                if (back.status === Image.Ready) reveal();
            }

            function reveal() {
                if (revealing || wanted === "") return;
                revealing = true;
                back.z = 1;
                front.z = 0;
                back.opacity = 0;
                back.scale = 1.05;
                fade.start();
            }

            function finish() {
                if (!revealing) return;
                revealing = false;
                fade.stop();
                const old = front;
                back.opacity = 1;
                back.scale = 1;
                old.opacity = 0;
                old.source = "";
                front = back;
                back = old;
                wanted = "";
            }

            component Layer: Image {
                id: layer
                anchors.fill: parent
                asynchronous: true
                cache: false
                smooth: true
                autoTransform: true
                opacity: 0
                fillMode: Wallpapers.fill === "fit" ? Image.PreserveAspectFit
                        : Wallpapers.fill === "stretch" ? Image.Stretch
                        : Image.PreserveAspectCrop
                sourceSize.width: win.pxW
                sourceSize.height: win.pxH

                onStatusChanged: {
                    if (status === Image.Ready && stage.back === layer && stage.wanted !== "")
                        stage.reveal();
                    else if (status === Image.Error && stage.back === layer)
                        stage.wanted = "";
                }
            }

            Layer { id: layerA }
            Layer { id: layerB }

            Loader {
                anchors.fill: parent
                z: 5
                active: Wallpapers.isVideo && Prefs.wallpaperEnabled
                sourceComponent: VideoLayer {
                    source: Wallpapers.videoUrl
                    playing: Wallpapers.videoShouldPlay
                    fill: Wallpapers.fill
                }
            }

            ParallelAnimation {
                id: fade
                NumberAnimation {
                    target: stage.back
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Theme.durSlow
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: stage.back
                    property: "scale"
                    from: 1.05
                    to: 1
                    duration: 900
                    easing.type: Easing.OutCubic
                }
                onFinished: stage.finish()
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: Wallpapers.dim
            Behavior on opacity {
                NumberAnimation { duration: Theme.durFast }
            }
        }
    }
}
