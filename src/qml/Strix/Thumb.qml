// The thumb of a choice of a few: it runs to the chosen one like a drop, the front ahead, the end after it.
import QtQuick

Rectangle {
    id: root

    /// The chosen option, and how far its row stands from the edge of the track
    property Item at: null
    property real off: 0

    readonly property real l1: at ? at.x + off : 0
    readonly property real r1: at ? at.x + at.width + off : 0
    property real l: 0
    property real r: 0
    function go(anim, now, to, first) {
        anim.stop()
        if (root.r <= root.l || Theme.reducedMotion) { root.l = root.l1; root.r = root.r1; return }
        anim.from = now; anim.to = to; anim.duration = first ? Theme.durFast + 40 : Theme.durSlow
        anim.restart()
    }
    onL1Changed: go(left, l, l1, l1 < l)
    onR1Changed: go(right, r, r1, r1 > r)
    NumberAnimation { id: left; target: root; property: "l"; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    NumberAnimation { id: right; target: root; property: "r"; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }

    x: l
    width: Math.max(0, r - l)
    radius: Theme.radiusMd - Theme.space1
    color: Theme.alpha(Theme.text, 0.10)
    visible: !!at
    Lit { radius: root.radius; lies: 1.6; dust: 0; answers: false; ink: LightFall.glow }
}
