// How strong a wireless signal is, as the fan of its waves: a dot and three arcs over it, as many
// lit as the signal reaches. Off, every arc is faint and a stroke runs through the fan.
//   Signal { width: 48; height: 36; strength: 0.72 }
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property real strength: 0
    property bool on: true

    /// Arcs lit: one from a quarter, two from a half, three from three quarters
    readonly property int lit: !on ? 0 : strength >= 0.75 ? 3 : strength >= 0.5 ? 2 : strength >= 0.25 ? 1 : 0
    readonly property real reach: Math.min(height - 3, width / 2 / Math.sin(Math.PI / 4))
    readonly property real ox: width / 2
    readonly property real oy: height - 3

    implicitWidth: 48
    implicitHeight: 36

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.lit >= 1 ? Theme.text : Theme.alpha(Theme.text, 0.2)
            strokeWidth: 1.75
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            PathAngleArc { centerX: root.ox; centerY: root.oy; radiusX: root.reach * 0.42; radiusY: radiusX; startAngle: -135; sweepAngle: 90; moveToStart: true }
        }
        ShapePath {
            strokeColor: root.lit >= 2 ? Theme.text : Theme.alpha(Theme.text, 0.2)
            strokeWidth: 1.75
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            PathAngleArc { centerX: root.ox; centerY: root.oy; radiusX: root.reach * 0.71; radiusY: radiusX; startAngle: -135; sweepAngle: 90; moveToStart: true }
        }
        ShapePath {
            strokeColor: root.lit >= 3 ? Theme.text : Theme.alpha(Theme.text, 0.2)
            strokeWidth: 1.75
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            PathAngleArc { centerX: root.ox; centerY: root.oy; radiusX: root.reach; radiusY: radiusX; startAngle: -135; sweepAngle: 90; moveToStart: true }
        }
        // Off: a stroke through the fan
        ShapePath {
            strokeColor: root.on ? "transparent" : Theme.textMuted
            strokeWidth: 1.75
            capStyle: ShapePath.RoundCap
            fillColor: "transparent"
            startX: root.ox - root.reach * 0.6
            startY: root.oy - root.reach * 0.95
            PathLine { x: root.ox + root.reach * 0.6; y: root.oy }
        }
    }
    Rectangle {
        width: 5
        height: 5
        radius: 2.5
        x: root.ox - 2.5
        y: root.oy - 2.5
        color: root.on ? Theme.text : Theme.alpha(Theme.text, 0.2)
    }
}
