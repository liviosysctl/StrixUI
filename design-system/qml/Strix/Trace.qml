// A figure over the last minutes, drawn like an engraving: the line of its values, hair strokes under
// it at the pitch of the hatching, and the newest value as a dot in the accent. values run oldest
// first; the newest stands at the right edge and older ones run off to the left, `span` of them to
// the width. high is the top of the scale: 1 for a share, 0 to fit the highest value shown. Two
// traces over one another share a scale by sharing high.
//   Trace { values: loads; high: 1 }
//   Trace { values: down; high: top }  Trace { values: up; high: top; hatched: false; color: Theme.textMuted }
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property var values: []
    property real high: 1
    /// How many values the width holds
    property int span: 60
    property color color: Theme.text
    /// Hair strokes under the line
    property bool hatched: true
    /// The newest value as a dot in the accent
    property bool marker: true

    readonly property real ceiling: high > 0 ? high : Math.max(1e-9, ...values) * 1.15
    readonly property real pitch: width / Math.max(1, span - 1)
    function px(i) { return width - (values.length - 1 - i) * pitch }
    function py(v) { return height - 1 - Math.max(0, Math.min(1, v / ceiling)) * (height - 5) }
    /// The value at x on the line, NaN left of the oldest one
    function at(x) {
        const n = values.length
        if (n === 0) return NaN
        const f = (n - 1) - (width - x) / pitch
        if (f < 0) return NaN
        const i = Math.floor(f), t = f - i
        return i + 1 < n ? values[i] * (1 - t) + values[i + 1] * t : values[n - 1]
    }

    implicitWidth: 120
    implicitHeight: 40

    // The ground line
    Rectangle { y: root.height - 1; width: root.width; height: Theme.lineHair; color: Theme.alpha(root.color, 0.18) }

    Repeater {
        model: root.hatched ? Math.max(0, Math.floor(root.width / Theme.hatch) + 1) : 0
        Rectangle {
            required property int index
            readonly property real v: root.at(root.width - index * Theme.hatch)
            visible: !isNaN(v)
            x: root.width - index * Theme.hatch - 0.5
            y: isNaN(v) ? root.height : root.py(v)
            width: 1
            height: Math.max(0, root.height - 1 - y)
            color: Theme.alpha(root.color, 0.18)
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: root.values.length > 1
        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.5
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap
            PathPolyline {
                path: root.values.map((v, i) => Qt.point(root.px(i), root.py(v))).filter(p => p.x >= -root.pitch)
            }
        }
    }

    // The newest value, with a ring of the plate around it so it stands off the line
    Rectangle {
        visible: root.marker && root.values.length > 0
        width: 9
        height: 9
        radius: 4.5
        x: root.width - 4.5
        y: root.values.length ? root.py(root.values[root.values.length - 1]) - 4.5 : 0
        color: Theme.accent
        border.width: 2
        border.color: Theme.surface
    }
}
