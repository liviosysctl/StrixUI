// What follows the pointer, on the one spring of the system: it gives the offset its thing takes.
// lift: a card rises toward the pointer when it is on it (rise, for its shadow and its light).
// lean: a button leans toward the pointer within reach. give: a small thing right beside the
// pointer moves out of its way and springs back. On a Stage it knows the pointer near it; alone,
// only on it. Under reduced motion nothing follows.
//   Item { transform: Translate { x: lean.dx; y: lean.dy } Lift { id: lean; kind: "lean" } }
import QtQuick

Item {
    id: root

    /// lift, lean or give
    property string kind: "lean"
    /// The item that moves; the one it sits in, unless set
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
    /// How near the pointer is, 0 to 1: 1 on the thing, falling off to 0 at the edge of reach. A
    /// card takes a quarter of the reach, so only the one under the pointer lifts; a small thing
    /// that gives way a fifth, so only those beside the pointer part and a row stays a row.
    readonly property real near: {
        if (!active || Theme.reducedMotion || !target || !pointer.over) return 0
        const px = pointer.x - centre.x
        const py = pointer.y - centre.y
        // Distance to the edge of the thing, not its middle
        const ex = Math.max(0, Math.abs(px) - target.width / 2)
        const ey = Math.max(0, Math.abs(py) - target.height / 2)
        const falloff = kind === "lift" ? Theme.reach / 4 : kind === "give" ? Theme.reach / 5 : Theme.reach
        return Math.max(0, 1 - Math.hypot(ex, ey) / falloff)
    }
    /// Where the pointer is, seen from the middle of the thing: a unit vector
    readonly property point toward: {
        const px = pointer.x - centre.x
        const py = pointer.y - centre.y
        const d = Math.max(1, Math.hypot(px, py))
        return Qt.point(px / d, py / d)
    }

    /// 0 to 1: how far a card has risen
    property real rise: kind === "lift" ? near * near : 0
    property real dx: kind === "give" ? -toward.x * Theme.give * Math.pow(near, 1.5) : toward.x * Theme.lean * near
    property real dy: kind === "give" ? -toward.y * Theme.give * Math.pow(near, 1.5) : kind === "lift" ? -Theme.lift * rise : toward.y * Theme.lean * near

    Behavior on rise { enabled: !Theme.reducedMotion; SpringAnimation { spring: Theme.spring; damping: Theme.damping } }
    Behavior on dx { enabled: !Theme.reducedMotion; SpringAnimation { spring: Theme.spring; damping: Theme.damping } }
    Behavior on dy { enabled: !Theme.reducedMotion; SpringAnimation { spring: Theme.spring; damping: Theme.damping } }
}
