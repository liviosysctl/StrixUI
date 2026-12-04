// Answers the waves of its Stage: when a press somewhere on the surface runs past, the thing it sits
// in lights up for a moment as the wave reaches it, so a press is seen to travel. Rows, cards and
// chips carry one in their background:
//   background: Rectangle { radius: Theme.radiusMd; Echo { radius: parent.radius } }
import QtQuick

Rectangle {
    id: root

    readonly property Item stage: Theme.stageOf(root)
    /// How bright the light is at its peak
    property real peak: 0.06

    anchors.fill: parent
    color: Theme.text
    opacity: 0
    visible: opacity > 0.001

    SequentialAnimation {
        id: light
        PauseAnimation { id: wait; duration: 0 }
        NumberAnimation { target: root; property: "opacity"; to: root.peak; duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        NumberAnimation { target: root; property: "opacity"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeIn }
    }
    Connections {
        target: root.stage
        function onWave(x, y, kind) {
            if (kind !== "pulse" || Theme.reducedMotion || !root.parent || !root.parent.visible) return
            const d = root.stage.delay(x, y, root)
            // A press reaches as far as the pointer does
            if (d * Theme.wave > Theme.reach * 1.6) return
            wait.duration = d
            root.peak = 0.06 * (1 - 0.6 * d * Theme.wave / (Theme.reach * 1.6))
            light.restart()
        }
    }
}
