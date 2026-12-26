// The workspaces in the top bar as small moons: new where nothing is open, half where something is, full
// for the one that is seen; the light moves from one to the other. The one under the pointer grows where
// it stands. With `current` outside the row (a desktop that is none of them) none is full.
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

    readonly property int dot: 11
    readonly property int gap: dot
    readonly property int pad: Theme.space3

    implicitWidth: 2 * pad + count * dot + (count - 1) * gap
    implicitHeight: Theme.control

    Repeater {
        model: root.count
        Item {
            id: slot
            required property int index
            readonly property bool here: index === root.current
            readonly property bool holds: root.used.indexOf(index) >= 0
            x: root.pad + index * (root.dot + root.gap) - root.gap / 2
            width: root.dot + root.gap
            height: root.height
            Phase {
                anchors.centerIn: parent
                width: root.dot
                height: root.dot
                full: slot.here ? 1 : slot.holds ? 0.5 : 0
                ink: slot.here ? LightFall.glow : Theme.text
                opacity: slot.here || hh.hovered ? 1 : 0.62
                ring: Theme.alpha(Theme.text, 0.55)
                glow: slot.here ? 1.2 : 0
                scale: hh.hovered && !slot.here ? 1.35 : 1
                Behavior on full { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }
                Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
            }
            HoverHandler { id: hh; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: root.activated(slot.index) }
        }
    }
}
