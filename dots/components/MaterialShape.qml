import QtQuick
import "shapes/"
import "shapes/material-shapes.js" as MS

ShapeCanvas {
    id: root
    property string shape: "Circle"
    property real implicitSize: 18
    implicitWidth: implicitSize
    implicitHeight: implicitSize
    width: implicitSize
    height: implicitSize
    polygonIsNormalized: true

    readonly property var _getters: ({
        "Circle": MS.getCircle, "Square": MS.getSquare, "Slanted": MS.getSlanted, "Arch": MS.getArch,
        "Arrow": MS.getArrow, "Pill": MS.getPill, "Triangle": MS.getTriangle, "Diamond": MS.getDiamond,
        "ClamShell": MS.getClamShell, "Pentagon": MS.getPentagon, "Gem": MS.getGem, "Sunny": MS.getSunny,
        "Cookie6Sided": MS.getCookie6Sided, "Cookie9Sided": MS.getCookie9Sided, "Clover4Leaf": MS.getClover4Leaf,
        "SoftBurst": MS.getSoftBurst, "Flower": MS.getFlower, "Puffy": MS.getPuffy, "Heart": MS.getHeart,
        "Bun": MS.getBun, "Boom": MS.getBoom
    })
    roundedPolygon: {
        const g = _getters[shape];
        return g ? g() : MS.getCircle();
    }
}
