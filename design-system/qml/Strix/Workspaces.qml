// The workspaces in the top bar, on a plate of smoked glass as high as every control: small dots,
// used ones lighter, the current one a short accent bar. With `current` outside the dots (a desktop
// that is none of them) the bar fades and the dots stand in the middle.
// The bar moves elastically: its leading edge runs ahead and the trailing edge catches up. The dots
// beside the pointer part for it (Lift).
// With Quickshell bind count, current and used to Hyprland.workspaces (Quickshell.Hyprland).
import QtQuick

Item {
    id: root

    property int count: 5
    /// Index of the current workspace, from 0.
    property int current: 0
    /// Indices that hold windows.
    property var used: []
    signal activated(int index)

    readonly property int dot: 6
    readonly property int wide: 3 * dot
    readonly property int gap: dot
    readonly property int pad: Theme.space3
    property int previous: current
    /// One of the dots is the current one
    readonly property bool lit: current >= 0 && current < count

    function slotX(i) { return pad + i * (dot + gap) }

    implicitWidth: 2 * pad + count * dot + (count - 1) * gap + wide - dot
    implicitHeight: Theme.control

    Surface { anchors.fill: parent; elevation: "pop" }

    onCurrentChanged: {
        const forward = current > previous
        previous = current
        // Asked here, not from `lit`: that binding may still hold the value from before
        if (current < 0 || current >= count) return
        const l = slotX(current)
        leftEdge.to = l
        rightEdge.to = l + wide
        // the edge in the direction of travel goes first
        leftEdge.duration = forward ? Theme.durBase : Theme.durFast
        rightEdge.duration = forward ? Theme.durFast : Theme.durBase
        leftEdge.restart()
        rightEdge.restart()
    }

    Repeater {
        id: dots
        model: root.count
        Rectangle {
            readonly property bool here: index === root.current
            x: root.slotX(index) + (!root.lit ? (root.wide - root.dot) / 2 : index > root.current ? root.wide - root.dot : 0)
            y: (root.height - height) / 2
            width: root.dot
            height: root.dot
            radius: root.dot / 2
            scale: hh.hovered && !here ? 1.6 : 1
            // The dots beside the pointer part for it
            transform: Translate { x: part.dx; y: part.dy }
            Lift { id: part; kind: "give"; active: !hh.hovered }
            color: hh.hovered ? Theme.text : root.used.indexOf(index) >= 0 ? Theme.textMuted : Theme.borderStrong
            Behavior on x { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }
            Behavior on color { ColorAnimation { duration: Theme.durBase } }
            Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
            HoverHandler { id: hh; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: root.activated(index) }
        }
    }

    Rectangle {
        id: pill
        // the two edges, moved by leftEdge and rightEdge
        property real l: root.pad
        property real r: root.pad + root.wide
        Component.onCompleted: { l = root.slotX(root.lit ? root.current : 0); r = l + root.wide }
        opacity: root.lit ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
        x: l
        y: (root.height - height) / 2
        width: Math.max(root.dot, r - l)
        height: root.dot
        radius: root.dot / 2
        color: Theme.accent
    }

    NumberAnimation { id: leftEdge; target: pill; property: "l"; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    NumberAnimation { id: rightEdge; target: pill; property: "r"; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
}
