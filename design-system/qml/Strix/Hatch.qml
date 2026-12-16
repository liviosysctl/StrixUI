// How full something is, as a row of engraved strokes: the strokes up to the share in the ink, the
// rest faint, the one on the edge in between. For a store that fills (the disk) and inside the
// outline of what holds it (the battery). value from 0 to 1; it moves to a new value on the one
// curve, so a change is seen as filling or emptying.
//   Hatch { width: 200; height: 24; value: 0.62 }
import QtQuick

Item {
    id: root

    property real value: 0
    property color color: Theme.text
    /// From one stroke to the next
    property real pitch: Theme.hatch
    property real stroke: 2

    readonly property int count: Math.max(1, Math.floor((width - stroke) / pitch) + 1)
    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown { NumberAnimation { duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    implicitWidth: 160
    implicitHeight: 24

    Repeater {
        model: root.count
        Rectangle {
            required property int index
            // How much of this stroke the share covers, 0 to 1
            readonly property real lit: Math.max(0, Math.min(1, root.shown * root.count - index))
            x: index * root.pitch
            width: root.stroke
            height: root.height
            radius: root.stroke / 2
            color: Theme.alpha(root.color, 0.14 + 0.86 * lit)
        }
    }
}
