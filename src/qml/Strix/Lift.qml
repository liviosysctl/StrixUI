// What the pointer does to a card, on the one spring of the system: it rises while the pointer is
// on it (rise, 0 to 1, for its light). It answers in place: nothing the pointer is on moves. On a
// Stage it knows the pointer near it; alone, only on it. Under reduced motion nothing rises.
//   Lift { id: lift; target: card }    Item { opacity: lift.rise }
import QtQuick

Item {
    id: root

    /// The item that rises; the one it sits in, unless set
    property Item target: parent
    property bool active: true
    readonly property Item stage: Theme.stageOf(root)
    /// The pointer in the stage's coordinates, or that of this item alone
    readonly property QtObject pointer: stage ? stage.pointer : own

    QtObject {
        id: own
        property real x: -10000
        property real y: -10000
        property bool over: false
    }
    // Alone it only knows the pointer on its own item
    anchors.fill: !root.stage && root.target === root.parent ? parent : undefined
    HoverHandler {
        enabled: !root.stage
        onPointChanged: { own.x = point.position.x; own.y = point.position.y }
        onHoveredChanged: own.over = hovered
    }

    /// The middle of the target where the pointer is measured
    readonly property point centre: {
        if (!target) return Qt.point(0, 0)
        void target.x; void target.y; void target.width; void target.height
        return stage ? target.mapToItem(stage, target.width / 2, target.height / 2) : Qt.point(target.width / 2, target.height / 2)
    }
    /// How near the pointer is, 0 to 1: 1 on the thing, falling off to 0 at a quarter of the
    /// reach, so only the card under the pointer rises
    readonly property real near: {
        if (!active || Theme.reducedMotion || !target || !pointer.over) return 0
        const px = pointer.x - centre.x
        const py = pointer.y - centre.y
        // Distance to the edge of the thing, not its middle
        const ex = Math.max(0, Math.abs(px) - target.width / 2)
        const ey = Math.max(0, Math.abs(py) - target.height / 2)
        return Math.max(0, 1 - Math.hypot(ex, ey) / (Theme.reach / 4))
    }

    /// 0 to 1: how far a card has risen
    property real rise: near * near

    Behavior on rise { enabled: !Theme.reducedMotion; SpringAnimation { spring: Theme.spring; damping: Theme.damping } }
}
