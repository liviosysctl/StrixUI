// Something cut into place like an engraving: hatched lines, finest in their middles, are cut from
// where you acted outwards and widen until they close into the thing itself. It is the mask of its
// parent's layer while it runs, and nothing at all after:
//   Surface { layer.enabled: cut.running; layer.effect: cut.effect; Engrave { id: cut } }
//   Column { id: col; layer.enabled: cut.running; layer.effect: cut.effect }  Engrave { id: cut; target: col }
// In a Column or a Row it stands beside the thing (target), so the positioner does not lay it out.
//   cut.play(x, y)    from x, y in the parent, or from its middle without them
//   cut.playFrom(fx, fy)   from a share of its size: (0.5, 0) is the middle of the top edge
// A thing that has no size yet (a window not shown yet) is cut in as soon as it has one.
//   cut.out(x, y)     the same backwards: the lines narrow back to the point and the thing is gone
// The lines nearest the point come first. Under reduced motion the thing is simply there.
import QtQuick
import QtQuick.Effects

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
        if (Theme.reducedMotion) { progress = 1; return }
        start(() => Qt.point(x === undefined ? width / 2 : x, y === undefined ? height / 2 : y))
    }
    function playFrom(fx, fy) {
        if (Theme.reducedMotion) { progress = 1; return }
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
        field.requestPaint()
        progress = 0
        cut.restart()
    }
    property var waiting: null
    onWidthChanged: if (waiting && width >= 2 && height >= 2) start(waiting)
    onHeightChanged: if (waiting && width >= 2 && height >= 2) start(waiting)
    function out(x, y) {
        if (Theme.reducedMotion || width < 2 || height < 2) { progress = 0; done(); return }
        cut.stop()
        originX = x === undefined ? width / 2 : x
        originY = y === undefined ? height / 2 : y
        field.requestPaint()
        out_.restart()
    }

    readonly property Component effect: Component {
        MultiEffect {
            maskEnabled: true
            maskSource: field
            maskThresholdMin: 1 - root.progress
            maskSpreadAtMin: 0.1
            brightness: root.glow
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

    Canvas {
        id: field
        anchors.fill: parent
        visible: false
        layer.enabled: true
        renderTarget: Canvas.Image
        // Painted for a cut only: a panel that changes its size would otherwise paint every frame
        onWidthChanged: if (root.running) requestPaint()
        onHeightChanged: if (root.running) requestPaint()
        onPaint: {
            const g = getContext("2d")
            const w = width, h = height, ox = root.originX, oy = root.originY
            g.clearRect(0, 0, w, h)
            const far = Math.max(1, Math.hypot(Math.max(ox, w - ox), Math.max(oy, h - oy)))
            const weight = d => Math.max(0.02, 1 - 0.8 * d / far)
            // A faint ground, so the last gaps close before the cut is over
            const ground = g.createRadialGradient(ox, oy, 0, ox, oy, far)
            ground.addColorStop(0, Qt.rgba(1, 1, 1, 0.3))
            ground.addColorStop(1, Qt.rgba(1, 1, 1, 0.02))
            g.fillStyle = ground
            g.fillRect(0, 0, w, h)
            // Lines at 45 degrees, as the hatching of a copper engraving: x - y = c
            const step = Theme.hatch * Math.SQRT2
            g.lineCap = "round"
            for (let c = -h; c < w + step; c += step) {
                const x0 = Math.max(0, c), y0 = x0 - c
                const x1 = Math.min(w, c + h), y1 = x1 - c
                if (x1 <= x0) continue
                // The point of the line nearest the origin, as a share of its length
                const len = Math.hypot(x1 - x0, y1 - y0)
                const t = Math.max(0, Math.min(1, ((ox - x0) + (oy - y0)) / (2 * len / Math.SQRT2)))
                const nx = x0 + (x1 - x0) * t, ny = y0 + (y1 - y0) * t
                const line = g.createLinearGradient(x0, y0, x1, y1)
                line.addColorStop(0, Qt.rgba(1, 1, 1, weight(Math.hypot(x0 - ox, y0 - oy))))
                line.addColorStop(t, Qt.rgba(1, 1, 1, weight(Math.hypot(nx - ox, ny - oy))))
                line.addColorStop(1, Qt.rgba(1, 1, 1, weight(Math.hypot(x1 - ox, y1 - oy))))
                g.strokeStyle = line
                // Wide and faint, then narrow and bright: the middle of a line is cut first
                for (const [width, a] of [[Theme.hatch * 1.1, 0.45], [Theme.hatch * 0.6, 0.75], [Theme.hatch * 0.22, 1]]) {
                    g.globalAlpha = a
                    g.lineWidth = width
                    g.beginPath()
                    g.moveTo(x0, y0)
                    g.lineTo(x1, y1)
                    g.stroke()
                }
            }
            g.globalAlpha = 1
        }
    }
}
