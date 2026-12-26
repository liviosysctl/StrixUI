// The owl of Strix: whole on the left, made of points on the right, as if the light stood on the left. The line
// between the two is a progress, and its lids are its mood.
//   StrixMark { width: 44 }                                           // the logo as it stands
//   StrixMark { progress: update.part }                               // 0 all points, 1 all whole
//   StrixMark { waiting: true }                                       // the line runs through again and again
//   StrixMark { once: true; onDone: window.enter() }                  // it wakes up, one time; again() repeats it
//   StrixMark { open: awake ? 1 : 0; Behavior on open { NumberAnimation { duration: Theme.durSlow } } }
// Any size: it fills the width, or the height where that is smaller, and stands in the middle. Up to 28 pixels wide
// there is no room for points and the right side is a tone, up to 64 the points are coarse. It draws only while
// something changes.
import QtQuick
import QtQuick.Shapes
import "mark.js" as Mark

Item {
    id: root

    /// Where the line stands. In the middle it is the logo
    property real progress: 0.5
    /// The lids: 0 asleep, 1 awake
    property real open: 1
    /// Wide open, 0 to 1
    property real wide: 0
    /// Something is wrong: the beak turns red
    property bool bad: false
    property color ink: Theme.light
    property color accent: Theme.accent
    /// Something goes on and nobody knows how long
    property bool waiting: false
    /// It is drawn one time, from nothing until it is awake
    property bool once: false
    /// Off, `waiting` ends its round and `once` stays where it is
    property bool running: true

    /// The one drawing is done. Under reduced motion at once
    signal done()
    function again() { if (once) drawing.restart() }

    implicitWidth: 96
    implicitHeight: Math.round(width / 1.72)
    Accessible.role: waiting || once ? Accessible.Animation : Accessible.Graphic
    Accessible.name: waiting || once ? "Loading" : "Strix"

    /// Where the one drawing is
    property real drawn: 0
    NumberAnimation {
        id: drawing
        target: root
        property: "drawn"
        from: 0; to: 1
        duration: 1.7 * Theme.durLoop
        running: root.once && root.running
        onFinished: root.done()
    }
    // A round begins where the line stands: it runs to the end, a second line follows it and leaves points behind, and
    // it comes in again from the left
    Loop { id: loop; running: root.waiting && root.running && !root.once; duration: 4 * Theme.durLoop }

    /// How far a part of the one drawing is that begins and ends at these moments of it
    function part(from, to) {
        const t = Math.max(0, Math.min(1, (drawn - from) / (to - from)))
        return t * t * (3 - 2 * t)
    }
    /// The progress as it is shown, on its way to the one that is asked for
    property real shown: progress
    Behavior on shown { SmoothedAnimation { velocity: -1; duration: Theme.durSlow } }

    readonly property real lid: once ? open * part(0.6, 1) : open
    /// Across the box, from a little before it to a little behind it
    function across(share) { return 214 * share - 7 }

    /// The parts, in the order they lie on each other
    readonly property var parts: Mark.owl(lid, wide)

    // The drawing, whole. It is not seen itself: the shader reads it
    Item {
        id: figure
        width: 200
        height: 200
        Rectangle { anchors.fill: parent; color: "black" }
        Repeater {
            model: root.parts.length
            Shape {
                id: shape
                required property int index
                readonly property var part: root.parts[index]
                anchors.fill: parent
                preferredRendererType: Shape.GeometryRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: shape.part.kind === "ink" ? "#ff0000" : shape.part.kind === "accent" ? "#00ff00" : "#000000"
                    PathPolyline { path: shape.part.line }
                }
            }
        }
    }
    ShaderEffectSource {
        id: whole
        sourceItem: figure
        hideSource: true
        visible: false
        // Twice as fine as the screen, so its edges are as sharp as a line can be
        readonly property int side: Math.max(2, Math.round(2 * plate.width * Screen.devicePixelRatio))
        textureSize: Qt.size(side, side)
        samples: 4
        mipmap: true
    }
    ShaderEffect {
        id: plate
        anchors.centerIn: parent
        width: Math.min(root.width, root.height * 1.72)
        height: width
        property var form: whole
        property real grain: whole.side
        property real pitch: width > 64 ? 50 / 9 : 9.5
        property real small: width > 28 ? 0 : 1
        // The run of `waiting`, 0 to 1 the line, 1 to 2 the one behind it. It begins at the line that is shown, and
        // standing still that is all there is of it
        readonly property real run: {
            const slow = t => t * t * (3 - 2 * t)
            const start = 0.5 - Math.sin(Math.asin(1 - 2 * Math.max(0, Math.min(1, root.shown))) / 3)
            const at = (2 * loop.way + 0.88 * start) % 2
            return Math.floor(at) + slow(Math.min(1, (at % 1) / 0.88))
        }
        property real head: root.across(root.once ? root.shown * root.part(0.25, 0.8) : Math.min(1, run))
        property real tail: root.across(root.once ? 0 : Math.max(0, run - 1))
        property real grown: root.once ? root.part(0, 0.4) : 1
        property vector2d eye: Qt.vector2d(100 + Mark.EYE.dx, Mark.EYE.y)
        property vector2d beak: Qt.vector2d(100, Mark.BEAK.middle)
        property color ink: root.ink
        property color accent: Theme.mix(root.accent, Theme.alert, alarm)
        property real alarm: root.bad ? 1 : 0
        Behavior on alarm { NumberAnimation { duration: Theme.durFast } }
        fragmentShader: Qt.resolvedUrl("strixmark.frag.qsb")
    }
}
