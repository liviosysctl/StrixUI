// The selection that glides from row to row instead of jumping: the chosen row lies in the light.
// Rows with `glide: true` leave that look to it.
// As the highlight of a ListView it is moved by the view; elsewhere it follows `target`.
//   ListView { highlight: Glide {}; highlightMoveDuration: Theme.durBase; highlightMoveVelocity: -1 }
//   Glide { target: rows.itemAt(current) }
import QtQuick

Rectangle {
    id: root

    /// The row to sit under; leave empty as the highlight of a ListView
    property Item target: null
    /// How far it keeps from both ends of the row
    property real inset: 0

    x: (target ? target.x : 0) + inset
    y: target ? target.y : 0
    width: (target ? target.width : (parent ? parent.width : 0)) - 2 * inset
    height: target ? target.height : 0
    visible: !target || target.visible
    radius: Theme.radiusMd
    color: Theme.chosen
    Lit { id: light; radius: root.radius; lies: 1.7; dust: 1.4; answers: false; ink: LightFall.glow }
    // The light runs along the row it has come to
    onTargetChanged: light.shine()
    onYChanged: if (!target) come.restart()
    Timer { id: come; interval: 40; onTriggered: light.shine() }

    Behavior on y { enabled: !!root.target; NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    Behavior on height { enabled: !!root.target; NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
}
