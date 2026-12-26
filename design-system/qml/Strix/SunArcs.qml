// The ways of the sun over the sky through the year, as fine lines from east to west: that of today is lit in the colour
// of the picture, and the
// sun or the moon stands where it stands now. It counts nothing itself; the caller gives every place as a point of
// its azimuth and its height over the horizon, both in degrees.
//   SunArcs { days: weeks.map(d => wayOf(d)); today: wayOf(now)
//             stands: Qt.point(moon.az, moon.alt); full: moon.lit; lean: moon.edge - Math.PI / 2 }
// The horizon is its lower edge. Below it nothing is drawn, and without a height above 0 no disc stands there.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    /// One list of points for every line
    property var days: []
    property var today: []
    /// Where the sun or the moon is
    property point stands: Qt.point(0, -90)
    /// How much of it is lit and from where, as Phase has it: 1 is the sun
    property real full: 1
    property real lean: Math.PI + 0.45
    /// What the width covers, and how high the top is
    property real from: 45
    property real to: 315
    property real high: 68
    property string words

    implicitWidth: 420
    implicitHeight: 260

    readonly property real disc: Math.max(15, Math.min(24, width * 0.036))
    // The highest line and the disc on it stay inside
    function px(azimuth) { return (azimuth - from) / (to - from) * width }
    function py(height_) { return height - height_ / high * (height - disc * 0.7) }
    /// The part of a way that is over the horizon, cut where it meets it
    function above(way) {
        const out = []
        for (let i = 0; i < way.length; i++) {
            const a = way[i], b = way[i - 1]
            if (b && (a.y > 0) !== (b.y > 0)) { const t = b.y / (b.y - a.y); out.push(Qt.point(px(b.x + (a.x - b.x) * t), height)) }
            if (a.y > 0) out.push(Qt.point(px(a.x), py(a.y)))
        }
        return out
    }

    Accessible.role: Accessible.Graphic
    Accessible.name: words

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Theme.alpha(Theme.light, 0.24)
            strokeWidth: 0.8
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            PathMultiline { paths: root.width > 0 ? root.days.map(d => root.above(d)) : [] }
        }
    }
    // The light around the way of today, as wide strokes that hardly show
    Repeater {
        model: [[9, 0.10], [5.5, 0.16], [3.2, 0.26], [1.6, 1]]
        Shape {
            id: line
            required property var modelData
            required property int index
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.alpha(line.index < 3 ? Theme.accent : Theme.accentText, line.modelData[1])
                strokeWidth: line.modelData[0]
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                PathPolyline { path: root.width > 0 ? root.above(root.today) : [] }
            }
        }
    }
    Rectangle { anchors.bottom: parent.bottom; anchors.bottomMargin: -height; width: parent.width; height: Theme.lineHair; color: Theme.alpha(Theme.light, 0.34) }
    Phase {
        visible: root.stands.y > 0 && x > -width && x < root.width
        x: root.px(root.stands.x) - width / 2
        y: root.py(root.stands.y) - height / 2
        width: root.disc
        full: root.full
        lean: root.lean
    }
}
