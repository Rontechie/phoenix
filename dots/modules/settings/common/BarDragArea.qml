import QtQuick

MouseArea {
    id: root
    property var src: ({})
    property string label: ""
    property string icon: ""
    property bool isGroup: false

    property real _px: 0
    property real _py: 0
    property bool _moved: false

    preventStealing: true
    cursorShape: _moved ? Qt.ClosedHandCursor : Qt.OpenHandCursor

    onPressed: mouse => {
        _px = mouse.x;
        _py = mouse.y;
        _moved = false;
    }
    onPositionChanged: mouse => {
        if (!pressed) return;
        const p = mapToItem(null, mouse.x, mouse.y);
        if (!_moved && Math.abs(mouse.x - _px) + Math.abs(mouse.y - _py) > 8) {
            _moved = true;
            BarDrag.begin(root.src, root.label, root.icon, root.isGroup, p.x, p.y);
        }
        if (_moved) BarDrag.move(p.x, p.y);
    }
    onReleased: {
        if (_moved) BarDrag.finish();
        _moved = false;
    }
    onCanceled: {
        if (_moved) BarDrag.cancel();
        _moved = false;
    }
}
