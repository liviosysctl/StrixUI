// What moves the dots of a plate (Lit). They are not there until something calls them: a wave of light goes
// through them once as the plate appears, a ring runs out from where it is pressed, and around the pointer they
// come up, follow it and glimmer while it moves. At rest nothing is drawn again.
//   Dust { id: dust; plate: root; from: root.from; answers: root.answers }     // then its values into the shader
import QtQuick
import QtQuick.Window

Item {
    id: root

    /// Whose dots they are; all places are given in its pixels
    property Item plate: parent
    /// Where the light stands: the wave comes in from there
    property point from: Qt.point(0, 0)
    /// They answer the pointer and a press on the stage the plate stands on
    property bool answers: true
    /// That stage, where the plate holds it and does not stand on it
    property Item holds: null

    /// For the shader: the pointer and what trails behind it, how far the dots have come up there and how much they
    /// glimmer, and the wave as its middle, its front and its strength
    readonly property point pointer: near > 0 ? spot : Qt.point(-9999, -9999)
    readonly property point tail: near > 0 ? Qt.point(tx, ty) : pointer
    property real near: within ? 1 : 0
    property real stir: 0
    property real time: 0
    readonly property vector4d wave: Qt.vector4d(middle.x, middle.y, front, strength)

    visible: false

    readonly property Item stage: answers ? holds || Theme.stageOf(plate) : null
    readonly property point spot: stage && stage.pointer.over ? plate.mapFromItem(stage, stage.pointer.x, stage.pointer.y) : last
    property point last: Qt.point(-9999, -9999)
    // A plate the pointer is far from draws nothing
    readonly property bool within: !!stage && stage.pointer.over && spot.x > -160 && spot.y > -160 && spot.x < plate.width + 160 && spot.y < plate.height + 160
    onSpotChanged: {
        if (!within) return
        last = spot
        if (Theme.reducedMotion) return
        stir = 1
        still.restart()
    }
    Behavior on near { NumberAnimation { duration: Theme.durSlow } }

    property real tx: spot.x
    property real ty: spot.y
    // It starts at the pointer, not where it was the last time
    Behavior on tx { enabled: root.near > 0.15 && !Theme.reducedMotion; NumberAnimation { duration: 360; easing.type: Easing.OutQuad } }
    Behavior on ty { enabled: root.near > 0.15 && !Theme.reducedMotion; NumberAnimation { duration: 360; easing.type: Easing.OutQuad } }

    Timer { id: still; interval: 900; onTriggered: root.stir = 0 }
    Behavior on stir { NumberAnimation { duration: 700 } }
    NumberAnimation on time { from: 0; to: 3600; duration: 3600000; loops: Animation.Infinite; running: true; paused: running && (root.stir === 0 || root.near === 0) }

    property point middle: Qt.point(0, 0)
    property real front: 0
    property real strength: 0
    /// The light goes through them once
    function shine() {
        if (Theme.reducedMotion || !seen) return
        const w = plate.width, h = plate.height
        const x = Math.max(0, Math.min(w, from.x)), y = Math.max(0, Math.min(h, from.y))
        run(x, y, Math.hypot(Math.max(x, w - x), Math.max(y, h - y)), 1)
    }
    function run(x, y, far, power) {
        going.stop()
        middle = Qt.point(x, y)
        ahead.to = far + 120
        ahead.duration = dies.duration = Math.max(520, Math.min(1500, 380 + far * 1.1))
        dies.from = power
        going.start()
    }
    ParallelAnimation {
        id: going
        NumberAnimation { id: ahead; target: root; property: "front"; from: -40; easing.type: Easing.OutSine }
        NumberAnimation { id: dies; target: root; property: "strength"; to: 0; easing.type: Easing.InQuad }
    }
    Connections {
        target: root.stage
        function onWave(x, y, kind) {
            if (kind !== "pulse" || !root.seen) return
            const p = root.plate.mapFromItem(root.stage, x, y)
            if (p.x > -240 && p.y > -240 && p.x < root.plate.width + 240 && p.y < root.plate.height + 240) root.run(p.x, p.y, 260, 0.8)
        }
    }

    // Once it knows where the light stands
    readonly property bool seen: plate.visible && !!plate.Window.window && plate.Window.window.visible
    onSeenChanged: if (seen) soon.restart()
    Component.onCompleted: if (seen) soon.restart()
    Timer { id: soon; interval: 30; onTriggered: root.shine() }
}
