import QtQuick
import qs.config
import qs.services

Item {
    id: glass

    required property var screen          
    property real screenX: 0              
    property real screenY: 0
    property real radius: 14
    property real refraction: 18
    property real edgeWidth: 18
    property real blurRadius: 9
    property real chroma: 0.6
    property real rimLight: 0.6
    property color tint: "white"
    property real tintStrength: 0.06

    property bool hovered: false
    property real pointerX: 0
    property real pointerY: 0
    property real pointerRadius: Prefs.dockDropletSize
    property real pointerStrength: hovered ? 1 : 0
    Behavior on pointerStrength { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

    property bool shimmerEnabled: false
    property int shimmerInterval: 9000
    property int shimmerDelay: 0
    property real shimmerPhase: 0

    readonly property bool ready: wallpaper.status === Image.Ready
    readonly property real margin: refraction + blurRadius + 4

    SequentialAnimation {
        running: glass.shimmerEnabled && glass.visible && glass.ready
        loops: Animation.Infinite
        PauseAnimation { duration: glass.shimmerDelay }
        NumberAnimation { target: glass; property: "shimmerPhase"; from: 0; to: 1; duration: 1600; easing.type: Easing.InOutSine }
        PauseAnimation { duration: Math.max(0, glass.shimmerInterval - 1600 - glass.shimmerDelay) }
    }

    Image {
        id: wallpaper
        width: glass.screen.width
        height: glass.screen.height
        source: Wallpapers.url
        fillMode: Wallpapers.fill === "fit" ? Image.PreserveAspectFit
            : Wallpapers.fill === "stretch" ? Image.Stretch : Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
    }

    ShaderEffectSource {
        id: region
        sourceItem: wallpaper
        hideSource: true
        visible: false
        sourceRect: Qt.rect(glass.screenX - glass.margin, glass.screenY - glass.margin,
                            glass.width + 2 * glass.margin, glass.height + 2 * glass.margin)
        textureSize: Qt.size(Math.max(1, Math.ceil(sourceRect.width * glass.screen.devicePixelRatio)),
                             Math.max(1, Math.ceil(sourceRect.height * glass.screen.devicePixelRatio)))
    }

    ShaderEffect {
        anchors.fill: parent
        visible: glass.ready && glass.width > 0 && glass.height > 0

        property variant source: region
        property size itemSize: Qt.size(width, height)
        property real margin: glass.margin
        property real radius: glass.radius
        property real refraction: glass.refraction
        property real edgeWidth: glass.edgeWidth
        property real blurRadius: glass.blurRadius
        property real chroma: glass.chroma
        property real rimLight: glass.rimLight
        property real tintStrength: glass.tintStrength
        property color tint: glass.tint
        property point pointer: Qt.point(glass.pointerX, glass.pointerY)
        property real pointerStrength: glass.pointerStrength
        property real pointerRadius: glass.pointerRadius
        property real shimmer: glass.shimmerPhase
        property vector4d uvBounds: {
            var r = region.sourceRect;
            return Qt.vector4d(Math.max(0, -r.x / r.width), Math.max(0, -r.y / r.height),
                               Math.min(1, (glass.screen.width - r.x) / r.width),
                               Math.min(1, (glass.screen.height - r.y) / r.height));
        }

        fragmentShader: Qt.resolvedUrl("shaders/liquidglass.frag.qsb")
    }
}
