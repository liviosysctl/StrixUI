// The owl of Strix: whole on the left, made of points on the right, as if the light stood on the left. The line
// between the two is a progress, its lids are its mood, and it turns into a sign for every part of the system.
//   StrixMark { width: 44 }                                           // the logo as it stands
//   StrixMark { sign: "update"; progress: update.part }               // 0 all points, 1 all whole
//   StrixMark { sign: "backup"; from: ""; arrive: true }              // comes out of the owl when it is first seen
//   StrixMark { waiting: true }                                       // the line runs through again and again
//   StrixMark { once: true; onDone: window.enter() }                  // it wakes up, one time; again() repeats it
//   StrixMark { open: awake ? 1 : 0; Behavior on open { NumberAnimation { duration: Theme.durSlow } } }
// With another `sign` its parts, the eyes, the pupils and the beak, move to where they lie in that one, from wherever
// they are; then it does its gesture, once. The names of the signs are those of src/logo/signs.json: start, login,
// locked, terminal, homelab, git, backup, update, settings, search, files, albums, network, music, notifications,
// passwords and power. Any size: it stands in the middle. The owl may lie in a flat place, 1.72 wide to 1 high; a sign
// needs a square, but for start, login and passwords. Up to 28 pixels wide there is no room for points and the right
// side is a tone, up to 64 the points are coarse. It draws only while something changes.
import QtQuick
import QtQuick.Shapes
import "mark.js" as Mark

Item {
    id: root

    /// What the owl has turned into, "" for the owl itself
    property string sign: ""
    /// How it goes from one sign to the next: "bend", its parts bend into the new form; "points", the line goes away to
    /// the left and all of it changes as points; "blink", the lids close and open as something else
    property string way: "bend"
    /// It comes out of another sign, or out of the owl, when it is first seen
    property bool arrive: false
    property string from: ""
    /// No gesture after it has turned into something
    property bool quiet: false

    /// Where the line stands. In the middle it is the logo
    property real progress: 0.5
    /// The lids of the owl: 0 asleep, 1 awake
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
    /// Its gesture, once: the gears turn, the bell swings, the owl looks around
    function act() { if (!Theme.reducedMotion && turned >= 1 && !(arrive && !met)) gesture.restart() }

    /// It is turning into something
    readonly property bool turning: turn.running

    implicitWidth: 96
    // A sign is as high as it is wide
    implicitHeight: Math.round(width * stand.high)
    Accessible.role: waiting || once ? Accessible.Animation : Accessible.Graphic
    Accessible.name: waiting || once ? "Loading" : "Strix"

    // ---------------------------------------------------------------- the one drawing and the waiting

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

    // ---------------------------------------------------------------- turning into something

    /// The sign it is, or is turning into
    property string target: ""
    /// How it stood when it began to turn, and how far it is
    property var before: null
    property real turned: 1
    property real gone: 0
    property bool met: false
    property bool ready: false

    readonly property var goal: Mark.form(target, once ? open * part(0.6, 1) : open, wide)
    readonly property var stand: turned < 1 && before ? Mark.on(way, before, goal, turned) : Mark.still(goal)
    readonly property var moves: gesture.running ? Mark.act(target, gone) : null
    readonly property var lines: Mark.draw(stand, moves)
    /// It draws with as many things as it ever needed, so none is made anew on the way
    property int most: 0
    onLinesChanged: most = Math.max(most, lines.length)
    readonly property bool seen: visible && Window.window !== null && Window.window.visible

    function go(to) {
        if (to === target) return
        gesture.stop()
        const now = moves ? Mark.held(stand, moves) : stand
        turn.stop()
        if (Theme.reducedMotion || !seen) { before = null; turned = 1; target = to; return }
        before = now.of ? now : Mark.held(now, null)
        turned = 0
        target = to
        turn.start()
    }
    function meet() {
        if (met || !ready || !seen) return
        met = true
        if (arrive) go(sign)
    }
    onSignChanged: if (ready && (met || !arrive)) go(sign)
    onSeenChanged: meet()
    Component.onCompleted: {
        target = arrive && !Theme.reducedMotion ? from : sign
        ready = true
        most = Math.max(most, lines.length)
        meet()
    }

    NumberAnimation {
        id: turn
        target: root
        property: "turned"
        from: 0; to: 1
        duration: ({ "points": 1.07, "blink": 0.71 }[root.way] || 0.64) * Theme.durLoop
        onFinished: { root.before = null; if (!root.quiet) root.act() }
    }
    NumberAnimation { id: gesture; target: root; property: "gone"; from: 0; to: 1; duration: 0.79 * Theme.durLoop }

    // ---------------------------------------------------------------- the picture

    // The drawing, whole. It is not seen itself: the shader reads it
    Item {
        id: figure
        width: 200
        height: 200
        Rectangle { anchors.fill: parent; color: "black" }
        Repeater {
            model: root.most
            Shape {
                id: shape
                required property int index
                readonly property var line: root.lines[index] || null
                anchors.fill: parent
                visible: line !== null
                preferredRendererType: Shape.GeometryRenderer
                ShapePath {
                    fillColor: shape.line ? shape.line.fill : "transparent"
                    strokeColor: shape.line ? shape.line.stroke : "transparent"
                    strokeWidth: shape.line && shape.line.width > 0 ? shape.line.width : -1
                    fillRule: ShapePath.WindingFill
                    capStyle: ShapePath.FlatCap
                    joinStyle: ShapePath.RoundJoin
                    PathPolyline { path: shape.line ? shape.line.line : [] }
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
        width: Math.min(root.width, root.height / root.stand.high)
        height: width
        property var form: whole
        property real grain: whole.side
        // As large as it is when it stands, so the points do not change on the way
        readonly property real size: Math.min(root.width, root.height / root.goal.high)
        property real pitch: Mark.NET.pitch * (size > 64.5 ? 1 : 1.5)
        property real small: size > 28.5 ? 0 : 1
        // The run of `waiting`, 0 to 1 the line, 1 to 2 the one behind it. It begins at the line that is shown, and
        // standing still that is all there is of it
        readonly property real run: {
            const slow = t => t * t * (3 - 2 * t)
            const start = 0.5 - Math.sin(Math.asin(1 - 2 * Math.max(0, Math.min(1, root.shown))) / 3)
            const at = (2 * loop.way + 0.94 * start) % 2
            return Math.floor(at) + slow(Math.min(1, (at % 1) / 0.94))
        }
        readonly property real line: across(root.once ? root.shown * root.part(0.25, 0.8) : Math.min(1, run))
        /// Across the box, from a little before it to a little behind it
        function across(share) { return 214 * share - 7 }
        property real head: line + (-8 - line) * root.stand.away
        property real tail: across(root.once ? 0 : Math.max(0, run - 1))
        property real grown: root.once ? root.part(0, 0.4) : 1
        property real fade: root.stand.fade
        property vector2d net: Qt.vector2d(Mark.NET.x, Mark.NET.y)
        property color ink: root.ink
        property color accent: Theme.mix(root.accent, Theme.alert, alarm)
        property real alarm: root.bad ? 1 : 0
        Behavior on alarm { NumberAnimation { duration: Theme.durFast } }
        fragmentShader: Qt.resolvedUrl("strixmark.frag.qsb")
    }
}
