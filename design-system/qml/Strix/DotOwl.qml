// The owl of a theme that moves instead of a still plate, in dots, filling its parent: Bubo flies
// on and on (mode "loop"), Nebulosa turns its head to whoever moves the pointer over it and looks
// away again when it is left alone (mode "turn"). The frames come from an atlas (Theme.motion),
// the dots from the graphics card (dotowl.frag). Dots near the pointer grow, a press runs out as a
// wave, and when the owl comes its dots are set from the top. It draws about 30 times a second,
// not at the rate of the screen, and under reduced motion it stands still.
//   DotOwl { anchors.fill: parent; motion: Theme.motion() }
import QtQuick

Item {
    id: root

    /// What Theme.motion(id) gives; null shows nothing
    property var motion: null
    /// Between two dots, in pixels
    property real pitch: 4
    /// False stops the clock, while nobody can see the owl
    property bool running: true
    /// The atlases are loaded: until then whatever lies below shows
    readonly property bool ready: lightImage.status === Image.Ready && shapeImage.status === Image.Ready

    readonly property bool still: Theme.reducedMotion
    /// Seconds since the owl came
    property real now: 0
    property real begun: Date.now()
    property real revealAt: -10
    /// When the pointer last moved over the owl
    property real lastMove: -100
    /// Where the clip of a turning owl stands, in its seconds, and which way it runs
    property real clipTime: motion && motion.turn ? motion.turn[0] : 0
    property int direction: 0
    property real pointerX: -1e4
    property real pointerY: -1e4
    property real presence: 0
    property var waves: [Qt.vector4d(0, 0, -100, 0), Qt.vector4d(0, 0, -100, 0), Qt.vector4d(0, 0, -100, 0), Qt.vector4d(0, 0, -100, 0)]
    property int nextWave: 0
    /// A flying owl leans a little toward the pointer
    property real lean: 0

    // Where the owl's frame lies: as large as its box allows, centred on place[0], its top at place[1]
    readonly property real aspect: motion ? motion.cell[0] / motion.cell[1] : 1
    readonly property real owlWidth: motion ? Math.min(motion.place[2] * width, motion.place[3] * height * aspect) : 0
    readonly property real owlHeight: owlWidth / aspect
    readonly property real owlX: motion ? motion.place[0] * width - owlWidth / 2 + lean : 0
    readonly property real owlY: motion ? motion.place[1] * height + (motion.mode === "loop" && !still ? Math.sin(now * 0.7) * 10 : 0) : 0

    /// The two frames shown and how much of the second
    readonly property vector4d frames: {
        const m = motion
        if (!m) return Qt.vector4d(0, 0, 0, 0)
        if (still) return Qt.vector4d(m.rest, m.rest, 0, 0)
        if (m.mode === "turn") {
            const f = Math.min(clipTime * m.fps, m.frames - 1)
            const a = Math.floor(f)
            return Qt.vector4d(a, Math.min(a + 1, m.frames - 1), f - a, 0)
        }
        const f = (now * m.fps) % m.frames
        const a = Math.floor(f)
        return Qt.vector4d(a, (a + 1) % m.frames, f - a, 0)
    }

    function restart() {
        begun = Date.now()
        now = 0
        revealAt = still ? -10 : 0.1
        lastMove = -100
        clipTime = motion && motion.turn ? motion.turn[0] : 0
        direction = 0
    }
    onMotionChanged: restart()
    onReadyChanged: if (ready) restart()

    // A turning owl: towards you while the pointer moves, back and forth between facing and the end
    // of the clip while it keeps moving, and away again four seconds after it stopped
    function turn(dt) {
        const t = motion.turn
        const active = now - lastMove < 4
        if (active) {
            if (clipTime < t[1] || direction === 0) direction = 1
            if (clipTime >= t[2]) direction = -1
            if (direction === -1 && clipTime <= t[1]) direction = 1
        } else {
            direction = clipTime > t[0] ? -1 : 0
        }
        clipTime = Math.min(t[2], Math.max(t[0], clipTime + direction * dt))
    }

    Timer {
        interval: 33
        repeat: true
        running: root.running && root.visible && root.ready && !root.still && root.motion !== null
        onTriggered: {
            const before = root.now
            root.now = (Date.now() - root.begun) / 1000
            const dt = Math.min(root.now - before, 0.1)
            if (root.motion.mode === "turn") root.turn(dt)
            const want = root.pointerX > -1e3 ? (root.pointerX / Math.max(1, root.width) - 0.5) * 60 : 0
            root.lean += (root.motion.mode === "loop" ? want - root.lean : -root.lean) * 0.03
            root.presence += ((area.containsMouse ? 1 : 0) - root.presence) * 0.15
        }
    }

    Image { id: lightImage; visible: false; asynchronous: true; cache: false; source: root.motion ? root.motion.light : "" }
    Image { id: shapeImage; visible: false; asynchronous: true; cache: false; source: root.motion ? root.motion.shape : "" }

    ShaderEffect {
        anchors.fill: parent
        visible: root.motion !== null && root.ready
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

        readonly property variant lightTex: lightImage
        readonly property variant shapeTex: shapeImage
        readonly property real pitch: root.pitch
        readonly property real time: root.now
        readonly property real revealAt: root.revealAt
        readonly property real glow: 1.3
        readonly property real lift: Theme.variant === "light" ? 1 : 0
        readonly property size size: Qt.size(Math.max(1, root.width), Math.max(1, root.height))
        readonly property vector4d rect: Qt.vector4d(root.owlX, root.owlY, Math.max(1, root.owlWidth), Math.max(1, root.owlHeight))
        readonly property vector4d frames: root.frames
        readonly property vector4d grid: root.motion ? Qt.vector4d(root.motion.cols, root.motion.rows, root.motion.cell[0], root.motion.cell[1]) : Qt.vector4d(1, 1, 1, 1)
        readonly property vector4d fade: root.motion ? Qt.vector4d(root.motion.fade[0], root.motion.fade[1], root.motion.fade[2], root.motion.fade[3]) : Qt.vector4d(0, 0, 0, 0)
        readonly property color ground: Theme.background
        readonly property color ink: Theme.text
        readonly property color accent: Theme.accent
        readonly property vector4d ring: root.motion && root.motion.ring
            ? Qt.vector4d(root.owlX + root.motion.ring[0] * root.owlWidth, root.owlY + root.motion.ring[1] * root.owlHeight, root.motion.ring[2] * root.owlWidth, 1)
            : Qt.vector4d(0, 0, 0, 0)
        readonly property vector4d pointer: Qt.vector4d(root.pointerX, root.pointerY, root.still ? 0 : root.presence, 0)
        readonly property vector4d wave0: root.waves[0]
        readonly property vector4d wave1: root.waves[1]
        readonly property vector4d wave2: root.waves[2]
        readonly property vector4d wave3: root.waves[3]
        fragmentShader: Qt.resolvedUrl("dotowl.frag.qsb")
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.motion !== null
        onPositionChanged: (mouse) => {
            root.pointerX = mouse.x
            root.pointerY = mouse.y
            root.lastMove = root.now
        }
        onPressed: (mouse) => {
            root.lastMove = root.now
            if (!root.still) {
                const w = root.waves.slice()
                w[root.nextWave] = Qt.vector4d(mouse.x, mouse.y, root.now, 1)
                root.waves = w
                root.nextWave = (root.nextWave + 1) % 4
            }
            // What lies below still gets the press
            mouse.accepted = false
        }
    }
}
