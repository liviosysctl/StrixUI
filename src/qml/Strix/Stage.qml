// Where the pointer is on one surface of the shell, and the waves that run across it. Everything on
// it that answers the pointer (Lift) or a press (a row, a card, a chip) finds it by walking
// up (Theme.stageOf). Put one at the root of every window, or let the panel be one:
//   PanelWindow { Stage { anchors.fill: parent; Surface { ... } } }
//   Surface { stage: true; ... }
// A press anywhere on it, also on a button, sends a pulse that runs out at Theme.wave px per ms; what
// it reaches answers when it arrives (delay). Opening a panel sends `arrive` from the button that
// opened it. Without a stage everything still works, only on its own: under the pointer, not near it.
import QtQuick

Item {
    id: root

    /// It is a stage; a Surface holds one that is only a stage when asked
    property bool strixStage: true

    /// Where the pointer is on the stage, and whether it is on it at all
    readonly property QtObject pointer: QtObject {
        property real x: -10000
        property real y: -10000
        property bool over: false
    }

    /// A wave runs out from x, y. kind: pulse (a press), arrive (something opened from there)
    signal wave(real x, real y, string kind)
    /// How long a wave from x, y takes to reach the middle of `item`
    function delay(x, y, item) {
        if (!item) return 0
        const c = item.mapToItem(root, item.width / 2, item.height / 2)
        return Math.hypot(c.x - x, c.y - y) / Theme.wave
    }
    /// A wave from the middle of `item`
    function waveFrom(item, kind) {
        if (!item || Theme.reducedMotion) return
        const c = item.mapToItem(root, item.width / 2, item.height / 2)
        root.wave(c.x, c.y, kind)
    }

    // A mouse reports far more often than the screen is drawn: what follows the pointer reads it
    // once a frame, so every movement costs one round of work per frame at most
    QtObject {
        id: raw
        property real x: -10000
        property real y: -10000
        property bool fresh: false
    }
    HoverHandler {
        enabled: root.strixStage
        onPointChanged: {
            // After every frame Qt says again where the pointer is: only a movement is news, or it would draw for ever
            if (point.position.x === raw.x && point.position.y === raw.y) return
            raw.x = point.position.x
            raw.y = point.position.y
            raw.fresh = true
        }
        onHoveredChanged: root.pointer.over = hovered
    }
    FrameAnimation {
        running: raw.fresh
        onTriggered: {
            root.pointer.x = raw.x
            root.pointer.y = raw.y
            raw.fresh = false
        }
    }
    PointHandler {
        enabled: root.strixStage
        acceptedButtons: Qt.LeftButton
        onActiveChanged: if (active && !Theme.reducedMotion) root.wave(point.position.x, point.position.y, "pulse")
    }
}
