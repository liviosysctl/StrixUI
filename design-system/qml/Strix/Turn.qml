// Turns its target over like a page or a card: it folds to its edge, shows its other face and
// unfolds from there. What changes in between is the callback's: a page of Settings, the plate of an
// card, the next window of the switcher.
//   Turn { id: turn; target: page }      turn.over(() => page.current = next)
// Under reduced motion the change simply happens.
import QtQuick

Item {
    id: root

    property Item target: parent
    /// Fold about the vertical middle (a card, a page) or the horizontal one (a figure)
    property bool vertical: false
    /// 1 standing, 0 on its edge
    property real fold: 1
    readonly property bool running: turning.running
    property var swap: null
    /// Put the fold on the target by itself; off for a target with a transform of its own, which
    /// then lists `scaling` among its transforms
    property bool apply: true
    readonly property alias scaling: scale

    function over(callback) {
        if (Theme.reducedMotion) { if (callback) callback(); return }
        root.swap = callback || null
        turning.restart()
    }

    visible: false
    Component.onCompleted: if (target && apply) target.transform = [scale]
    Scale {
        id: scale
        origin.x: root.target ? root.target.width / 2 : 0
        origin.y: root.target ? root.target.height / 2 : 0
        xScale: root.vertical ? 1 : Math.max(0.02, root.fold)
        yScale: root.vertical ? Math.max(0.02, root.fold) : 1
    }
    SequentialAnimation {
        id: turning
        NumberAnimation { target: root; property: "fold"; to: 0; duration: Theme.durFlip / 2; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeIn }
        ScriptAction { script: { if (root.swap) root.swap(); root.swap = null } }
        NumberAnimation { target: root; property: "fold"; to: 1; duration: Theme.durFlip / 2; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring }
    }
}
