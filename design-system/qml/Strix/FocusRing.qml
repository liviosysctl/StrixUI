// The one focus ring: four round corners that close in on what has the keyboard. With `hovers` they come
// for the pointer too, fainter. It surrounds its parent (a control's background or indicator); `target`
// is the control whose focus counts.
import QtQuick

Item {
    id: ring

    property var target: parent
    property real targetRadius: Theme.radiusMd
    property real radius: targetRadius + 5
    property bool hovers: false

    readonly property bool keyed: !!target && !!target.visualFocus
    readonly property bool near: hovers && !!target && !!target.hovered && !target.down
    property real here: keyed || near ? 1 : 0
    Behavior on here { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    anchors.fill: parent
    anchors.margins: -5
    visible: here > 0.01
    z: 10

    ShaderEffect {
        anchors.fill: parent
        anchors.margins: -6 * (1 - ring.here)
        opacity: ring.here
        property size size: Qt.size(width, height)
        property real radius: Math.min(ring.radius, width / 2, height / 2)
        property real arm: 5
        property real wide: ring.keyed ? 2 : 1.5
        property color ink: ring.keyed ? Theme.focus : Theme.alpha(Theme.light, 0.75)
        fragmentShader: Qt.resolvedUrl("corners.frag.qsb")
    }
}
