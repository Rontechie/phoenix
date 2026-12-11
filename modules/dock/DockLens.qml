import QtQuick
import qs.config
import "DockMagnification.js" as Mag

Item {
    id: lens

    required property bool lensOn
    required property bool hovered
    required property real size          
    required property real spacing
    required property int count
    required property real rowLength     
    required property real appsOffset    
    required property real windowLength
    required property real padding
    required property string alignment

    readonly property real maxScale: Prefs.dockMagnificationScale
    readonly property real pitch: size + spacing
    readonly property var profile: ({
        fast: { lag: 35, grow: 160 },
        smooth: { lag: 95, grow: 340 }
    })[Prefs.dockMagnificationMotion] || { lag: 60, grow: 240 }

    property real strength: 0
    property real pointer: 0
    property real target: 0
    property real _pointerSpeed: 0
    property real _strengthSpeed: 0
    property real _restLength: 0
    property real _restOffset: 0
    property int _restCount: 0
    readonly property real _goal: lensOn && hovered ? 1 : 0

    function track(p) {
        if (!lensOn) return;
        const resting = strength <= 0.001;
        if (resting) {
            _restLength = rowLength;
            _restOffset = appsOffset;
            _restCount = count;
        }
        const base = _restLength + (count - _restCount) * pitch;
        const origin = alignment === "start" ? 8 + padding
            : alignment === "end" ? windowLength - 8 - padding - base
            : (windowLength - base) / 2;
        target = p - origin;
        if (resting) { pointer = target; _pointerSpeed = 0; }
    }

    function weight(i) {
        if (!lensOn || strength <= 0) return 0;
        const half = pitch / 2;
        const radius = Math.max(pitch, Prefs.dockMagnificationRadius * pitch);
        const curve = Prefs.dockMagnificationCurve;
        const peak = Mag.cellAverage(0, half, 0, radius, curve);
        return Mag.cellWeight(_restOffset + i * pitch + size / 2, half, pointer, radius, curve, strength, peak);
    }
    function scaleAt(i) { return Mag.contentScale(weight(i), maxScale, 1); }
    function extra(i) { return Mag.layoutExtra(weight(i), maxScale, size, 1, true); }

    onLensOnChanged: if (!lensOn) { strength = 0; _strengthSpeed = 0; }

    FrameAnimation {
        running: lens.lensOn && (lens.strength !== lens._goal || (lens.strength > 0 && lens.pointer !== lens.target))
        onTriggered: {
            const dt = Math.min(frameTime, 0.05);
            const p = Mag.springStep(lens.pointer, lens._pointerSpeed, lens.target, Mag.trackingOmega(lens.profile.lag), dt);
            const s = Mag.springStep(lens.strength, lens._strengthSpeed, lens._goal, Mag.settleOmega(lens.profile.grow), dt);
            const there = Math.abs(lens.target - p.position) < 0.05 && Math.abs(p.velocity) < 8;
            const grown = Math.abs(lens._goal - s.position) < 0.002 && Math.abs(s.velocity) < 0.05;
            lens.pointer = there ? lens.target : p.position;
            lens._pointerSpeed = there ? 0 : p.velocity;
            lens.strength = grown ? lens._goal : Math.max(0, Math.min(1, s.position));
            lens._strengthSpeed = grown ? 0 : s.velocity;
        }
    }
}
