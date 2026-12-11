import QtQuick
import qs.theme

Item {
    id: body

    property var hub: null              
    property bool active: false         
    property int wantWidth: 280         
    property int cardHeight: 160
    property int cardWidth: wantWidth

    readonly property bool notch: true
    readonly property color cardFill: hub ? hub.cardFill : Theme.surfaceContainerHigh
    readonly property real flare: hub ? hub.flare : 0

    signal opened()
    signal closed()

    readonly property real travel: 22
    property real slide: 0

    width: cardWidth
    height: cardHeight
    x: hub ? hub.cardCx - width / 2 + slide : 0
    y: hub ? hub.cardTop : 0
    opacity: 0
    visible: opacity > 0.001

    onActiveChanged: {
        outAnim.stop();
        inAnim.stop();
        if (active) {
            slide = hub && hub.switching ? hub.dir * travel : 0;
            inAnim.restart();
            opened();
        } else {
            outAnim.restart();
            closed();
        }
    }

    ParallelAnimation {
        id: inAnim
        SequentialAnimation {
            PauseAnimation { duration: body.hub && body.hub.switching ? 70 : 0 }
            NumberAnimation { target: body; property: "opacity"; to: 1; duration: 190; easing.type: Easing.OutCubic }
        }
        NumberAnimation {
            target: body
            property: "slide"
            to: 0
            duration: 420
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.spatial
        }
    }
    ParallelAnimation {
        id: outAnim
        NumberAnimation { target: body; property: "opacity"; to: 0; duration: 110; easing.type: Easing.OutCubic }
        NumberAnimation {
            target: body
            property: "slide"
            to: body.hub ? -body.hub.dir * body.travel : 0
            duration: 220
            easing.type: Easing.OutCubic
        }
    }
}
