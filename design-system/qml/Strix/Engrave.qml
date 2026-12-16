// Something cut into place like an engraving: hatched lines, finest in their middles, are cut from
// where you acted outwards and widen until they close into the thing itself. It is the effect of
// its parent's layer while it runs, a shader on the graphics card (engrave.frag), and nothing at
// all after:
//   Surface { layer.enabled: cut.running; layer.effect: cut.effect; Engrave { id: cut } }
//   Column { id: col; layer.enabled: cut.running; layer.effect: cut.effect }  Engrave { id: cut; target: col }
// In a Column or a Row it stands beside the thing (target), so the positioner does not lay it out.
//   cut.play(x, y)    from x, y in the parent, or from its middle without them
//   cut.playFrom(fx, fy)   from a share of its size: (0.5, 0) is the middle of the top edge
// A thing that has no size yet (a window not shown yet) is cut in as soon as it has one.
//   cut.out(x, y)     the same backwards: the lines narrow back to the point and the thing is gone
// The lines nearest the point come first. Under reduced motion, and while Theme.engraving is off
// (as it is: a cut takes most of a second, too long for what a click opens), the thing is simply
// there.
import QtQuick

Item {
    id: root

    /// 0: only the finest middles of the lines near the point; 1: the whole thing
    property real progress: 1
    readonly property bool running: progress < 1
    property real originX: width / 2
    property real originY: height / 2
    /// A little brighter while it is cut, as fresh lines catch the light
    readonly property real glow: 0.18 * (1 - progress)
    /// How long a cut takes
    property int duration: Theme.durResolve
    /// The thing that is cut in: its size is the size of the lines; the one it sits in, unless set
    property Item target: parent
    /// How long it waits, hidden, before the first line: a window that is shown with its cut needs
    /// a moment to be on the screen
    property int hold: 0
    signal done()

    function play(x, y) {
        if (Theme.reducedMotion || !Theme.engraving) { progress = 1; return }
        start(() => Qt.point(x === undefined ? width / 2 : x, y === undefined ? height / 2 : y))
    }
    function playFrom(fx, fy) {
        if (Theme.reducedMotion || !Theme.engraving) { progress = 1; return }
        start(() => Qt.point(fx * width, fy * height))
    }
    /// Cuts in from the point `at` gives, once there is a size to cut
    function start(at) {
        out_.stop()
        if (width < 2 || height < 2) {
            root.waiting = at
            return
        }
        root.waiting = null
        const p = at()
        originX = p.x
        originY = p.y
        progress = 0
        cut.restart()
    }
    property var waiting: null
    onWidthChanged: if (waiting && width >= 2 && height >= 2) start(waiting)
    onHeightChanged: if (waiting && width >= 2 && height >= 2) start(waiting)
    function out(x, y) {
        if (Theme.reducedMotion || !Theme.engraving || width < 2 || height < 2) { progress = 0; done(); return }
        cut.stop()
        originX = x === undefined ? width / 2 : x
        originY = y === undefined ? height / 2 : y
        out_.restart()
    }

    // The cut runs on the graphics card (engrave.frag): nothing is painted for it beforehand
    readonly property Component effect: Component {
        ShaderEffect {
            readonly property real progress: root.progress
            readonly property real pitch: Theme.hatch
            readonly property real glow: root.glow
            readonly property point origin: Qt.point(root.originX, root.originY)
            readonly property size size: Qt.size(Math.max(1, root.width), Math.max(1, root.height))
            fragmentShader: Qt.resolvedUrl("engrave.frag.qsb")
        }
    }

    width: target ? target.width : 0
    height: target ? target.height : 0
    z: -10

    SequentialAnimation {
        id: cut
        PauseAnimation { duration: root.hold }
        NumberAnimation {
            target: root
            property: "progress"
            to: 1
            duration: root.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.easeOut
        }
        onFinished: root.done()
    }
    NumberAnimation {
        id: out_
        target: root
        property: "progress"
        to: 0
        // Leaving is one step faster
        duration: Math.round(root.duration * 0.6)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.easeIn
        onFinished: root.done()
    }
}
