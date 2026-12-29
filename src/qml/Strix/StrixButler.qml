// The butler of Strix, drawn like the owl: whole on the left, made of points on the right. He stands where the
// assistant speaks, greets with his hat, and turns into the owl that is made of his own parts.
//   StrixButler { width: 44 }                                         // he stands still and costs nothing
//   StrixButler { mood: chat.busy ? "thinking" : "rest" }
//   StrixButler { mood: "talking"; loudness: voice.level }            // 0 to 1: the glass glows, his rows carry the word
//   StrixButler { arrive: true; onOver: what => { if (what === "arrived") mood = "greeting" } }
//   StrixButler { owl: page.quiet }                                   // he becomes the owl, and he again
// The moods: rest, greeting, listening, thinking, talking, done, fault and asleep. Greeting, done and fault happen
// once, then he stands as at rest; again() repeats one. His mouth never moves.
// Any size: `width` is the box of the owl, so both are equally large beside each other. What flies around him reaches
// 18 % of it over its edges, so do not clip closer than that. Below 30 pixels there is no room for points and the
// right side is a tone, below 80 the points are coarse. It draws only while something changes; hidden, or under
// reduced motion, nothing runs and he stands as his mood ends.
import QtQuick
import QtQuick.Shapes
import "butler.js" as Butler

Item {
    id: root

    /// What he is doing. (`state` belongs to every Item already)
    property string mood: "rest"
    /// How loud he is while he talks, 0 to 1
    property real loudness: 0
    /// He is the owl. As the owl he only stands; a mood waits until he is back
    property bool owl: false
    /// How he becomes the owl and himself again: "swing", the brim snaps up into the ears; "turn", he turns his head as
    /// only owls can; "trick", the old one with the hat. Left empty they take turns out of a shuffled bag, never the
    /// same one twice in a row
    property string way: ""
    /// He comes out of gold dust when he is first seen
    property bool arrive: false
    /// At rest and asleep he breathes, and at rest he blinks and his glass flashes now and then. It draws all the time
    /// then
    property bool breathes: false
    property color ink: Theme.light
    property color accent: Theme.accent
    /// Off, he holds in the middle of what he is doing
    property bool running: true

    /// Something that happens once is over: "greeting", "done", "fault", "arrived", "owl" or "butler". Under reduced
    /// motion, and where nobody sees him, at once
    signal over(string what)
    /// His mood from its beginning
    function again() { if (ready) take() }
    /// Out of the dust once more
    function appear() {
        if (owl || turning !== "") return
        waits = false
        if (plain) { over("arrived"); return }
        pose = Butler.REST
        before = null
        doing = "rest"
        shown = 0
        show()
    }
    /// Something in him moves at this moment
    readonly property bool moves: clock.running

    implicitWidth: 96
    implicitHeight: width
    Accessible.role: Accessible.Graphic
    Accessible.name: owl ? "Strix" : "Butler"

    // ---------------------------------------------------------------- what he does

    /// The mood he is in; it follows `mood` when he is done with what comes first
    property string doing: "rest"
    /// Seconds in it, seconds of the clock, and how he held himself before
    property real since: 0
    property real now: 0
    property var before: null
    property var pose: Butler.REST
    /// How far he is the owl, and the way that runs
    property real turned: 0
    property string turning: ""
    property var bag: []
    property string last: ""
    /// Seconds since he began to appear, below 0 when he does not
    property real shown: -1
    /// His first moment is still to come
    property bool waits: false
    /// A mood that he could not take on yet
    property bool asked: false
    property bool ready: false
    property bool met: false
    readonly property var heard: Butler.silence()

    readonly property bool plain: Theme.reducedMotion || !view.seen
    readonly property bool busy: shown >= 0 || turning !== "" || before !== null || Butler.lively(doing, since, breathes && !owl, small) || (breathes && turned === 1)

    // It turns nothing here, but knows whether the place it lies in can be seen
    Loop { id: view; running: false }
    FrameAnimation {
        id: clock
        running: root.ready && root.running && root.busy && !root.waits && !root.plain
        onTriggered: root.tick(Math.min(0.1, frameTime))
    }

    /// So many seconds later. The clock calls it; with `running` off, whoever wants to look at a moment does
    function tick(seconds) {
        now += seconds
        since += seconds
        if (shown >= 0) {
            shown += seconds
            if (shown >= Butler.APPEARS) { shown = -1; pose = Butler.REST; settle(); over("arrived") }
        } else if (turning !== "") {
            // First he stands straight, then he turns
            if (Butler.stands(pose)) turned = Butler.within(turned + (owl ? 1 : -1) * seconds / Butler.WAYS[turning])
            if (turned === (owl ? 1 : 0)) { turning = ""; settle(); over(owl ? "owl" : "butler") }
        } else if (since >= Butler.LASTS[doing]) {
            const what = doing
            enter("rest")
            over(what)
        }
        show()
    }
    /// From how he holds himself now into a mood
    function enter(next) {
        before = pose === Butler.REST && next === "rest" ? null : pose
        since = 0
        doing = next
    }
    /// He has arrived somewhere and may do what was asked for: be the owl or not, or a mood
    function settle() {
        if (owl !== (turned === 1)) { turn(); return }
        if (owl) { enter("rest"); return }
        if (asked || !(mood in Butler.LASTS)) { asked = false; enter(Butler.known(mood)) } else enter("rest")
    }
    function turn() {
        if (way in Butler.WAYS) last = way
        else { bag = Butler.draw(bag, last); last = bag[0]; bag = bag.slice(1) }
        turning = last
        enter("rest")
    }
    /// All at once, for who is not seen or must not move: he stands as it ends
    function jump() {
        const what = []
        if (shown >= 0) what.push("arrived")
        if (turning !== "" || owl !== (turned === 1)) what.push(owl ? "owl" : "butler")
        shown = -1
        turning = ""
        turned = owl ? 1 : 0
        before = null
        if (doing in Butler.LASTS && !asked) what.push(doing)
        const next = owl ? "rest" : Butler.known(mood), once = next in Butler.LASTS
        if (asked && !owl) { asked = false; if (once) what.push(next) }
        doing = once ? "rest" : next
        since = 100
        pose = owl ? Butler.REST : Theme.reducedMotion ? Butler.still(next) : Butler.POSES[doing](since, 1, false)
        show()
        for (const w of what) over(w)
    }
    function take() {
        asked = true
        if (plain) { if (met || !(mood in Butler.LASTS)) jump(); return }
        if (owl || turning !== "" || shown >= 0 || waits) return
        asked = false
        enter(Butler.known(mood))
        show()
    }
    function meet() {
        if (met || !ready || !view.seen) return
        met = true
        if (waits) appear()
        else if (asked) take()
    }
    onMoodChanged: if (ready) take()
    onOwlChanged: {
        if (!ready) return
        waits = false
        if (plain) jump()
        else if (shown < 0 && turning === "") turn()
        // On the way he goes back as he came
    }
    onPlainChanged: if (ready && met) { if (plain) jump(); else if (Theme.reducedMotion === false) { pose = owl ? Butler.REST : Butler.POSES[doing](since, now, false); show() } }
    Component.onCompleted: {
        turned = owl ? 1 : 0
        waits = arrive && !owl && !Theme.reducedMotion
        ready = true
        if (!waits) take()
        show()
        meet()
    }
    Connections { target: view; function onSeenChanged() { root.meet() } }

    // ---------------------------------------------------------------- the picture

    readonly property real side: Math.min(width, height)
    readonly property bool small: side < 30
    readonly property bool coarse: side < 80
    onSmallChanged: if (ready) show()
    onCoarseChanged: if (ready) show()
    readonly property var net: Butler.net(coarse)

    /// The drawing, and the same with the right eye shut while it moves; the key says which one is there
    property var pieces: []
    property var closed: []
    property string drawn: ""
    /// He has closed an eye once
    property bool winked: false
    property var extra: ({ smear: 0, think: 0, thinkAt: 0 })
    property var grains: []
    property var rays: Butler.hush()
    property real loud: 0
    readonly property bool flying: shown >= 0 && shown < Butler.SITS

    function show() {
        const between = turning !== "" && turned > 0 && turned < 1
        if (shown >= 0) pose = Butler.arriving(shown)
        else {
            const free = breathes && turning === "" && !Theme.reducedMotion
            const next = turned > 0 ? Butler.owlPose(now, free) : plain ? pose : Butler.POSES[doing](since, now, free)
            const share = before ? Butler.soft(since * 1000 / Theme.durSlow) : 1
            pose = share < 1 ? Butler.mixed(before, next, share) : next
            if (share >= 1) before = null
        }
        // The drawing is made anew only when the form is another one
        const lid = pose.lid, key = between ? turning + turned : turned === 1 ? "owl" + lid + small : Butler.FORM.map(name => pose[name]).join() + small
        if (key !== drawn) {
            drawn = key
            if (between) extra = Butler.change(turning, turned)
            else if (extra.pieces) extra = { smear: 0, think: 0, thinkAt: 0 }
            const form = lids => turned === 1 ? Butler.owl(lids) : Butler.butler(pose, lids)
            pieces = between ? extra.pieces : form([lid, small ? lid : 0])
            if (!between && !small && lid > 0.01) { winked = true; closed = form([1, 1]) }
        }
        grains = flying && !small ? Butler.flight(shown, net.points, net.pitch) : between ? Butler.dust(turning, turned) : grains.length ? [] : grains
        if (pose.talk > 0) {
            // The glass stays lit where nothing is to flicker
            if (Theme.reducedMotion) { loud = 0.5; rays = Butler.hush(); return }
            Butler.hear(heard, now, doing === "talking" ? loudness : 0)
            loud = Butler.loud(heard, now, 0)
            rays = Butler.rays(heard, now, pose.talk, net.points, net.pitch, net.firstRow)
        }
    }

    component Drawing: Item {
        id: drawing
        property var pieces: []
        /// It draws with as many things as it ever needed, so none is made anew on the way
        property int most: 0
        onPiecesChanged: most = Math.max(most, pieces.length)
        width: Butler.BOX
        height: Butler.BOX
        Rectangle { anchors.fill: parent; color: "black" }
        Item {
            x: Butler.RIM
            y: Butler.RIM
            width: 200
            height: 200
            // All of him, as he bows
            transform: [
                Scale { origin.x: 100; origin.y: 170; yScale: root.pose.allHigh },
                Rotation { origin.x: 100; origin.y: 170; angle: root.pose.allTurn * 180 / Math.PI },
                Translate { x: root.pose.allSide; y: root.pose.allDown }
            ]
            Repeater {
                model: drawing.most
                Shape {
                    id: shape
                    required property int index
                    readonly property var piece: drawing.pieces[index] || null
                    anchors.fill: parent
                    visible: piece !== null
                    preferredRendererType: Shape.GeometryRenderer
                    ShapePath {
                        fillColor: shape.piece ? shape.piece.fill : "transparent"
                        strokeColor: shape.piece ? shape.piece.stroke : "transparent"
                        strokeWidth: shape.piece && shape.piece.width > 0 ? shape.piece.width : -1
                        fillRule: ShapePath.WindingFill
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathMultiline { paths: shape.piece ? shape.piece.lines : [] }
                    }
                }
            }
        }
    }
    // The drawing, whole. It is not seen itself: the shaders read it
    Drawing { id: figure; pieces: root.pieces }
    ShaderEffectSource {
        id: whole
        sourceItem: figure
        hideSource: true
        visible: false
        // Twice as fine as the screen, so its edges are as sharp as a line can be
        readonly property int side: Math.max(2, Math.min(2048, Math.round(2 * plate.width * Screen.devicePixelRatio)))
        textureSize: Qt.size(side, side)
        samples: 4
        mipmap: true
    }
    Loader {
        id: closing
        active: root.winked
        visible: false
        sourceComponent: ShaderEffectSource {
            sourceItem: Drawing { parent: root; pieces: root.closed }
            hideSource: true
            textureSize: whole.textureSize
            samples: 4
            mipmap: true
        }
    }
    // The points, one texel each. They are measured anew only when the form changes
    ShaderEffect {
        id: measured
        visible: !root.small
        width: Butler.CELLS.columns
        height: Butler.CELLS.rows
        blending: false
        property var form: whole
        // Nothing until there is one, and never `whole` in its place: an effect that has one source twice and then gives
        // up one of them no longer hears of either, and his points would stay behind
        property var shut: closing.item
        property real grain: whole.side
        property real pitch: root.net.pitch
        property real firstRow: root.net.firstRow
        fragmentShader: Qt.resolvedUrl("butlercells.frag.qsb")
    }
    ShaderEffectSource {
        id: grid
        sourceItem: root.small ? null : measured
        hideSource: true
        visible: false
        smooth: false
        textureSize: Qt.size(Butler.CELLS.columns, Butler.CELLS.rows)
    }
    ShaderEffect {
        id: plate
        anchors.centerIn: parent
        // The middle of him is the middle of his place, and not of a pixel beside it
        anchors.alignWhenCentered: false
        width: root.side * Butler.BOX / 200
        height: width
        visible: !root.waits
        property var form: whole
        property var cells: grid
        property real pitch: root.net.pitch
        property real firstRow: root.net.firstRow
        property real small: root.small ? 1 : 0
        property real lid: root.pose.lid > 0.01 && (root.turned === 0 || root.turned === 1) ? root.pose.lid : 0
        property real smear: root.extra.smear
        property real breath: root.pose.breath
        property real breathAt: (root.now * 1.3) % (2 * Math.PI)
        property real think: Math.max(root.pose.think, root.extra.think)
        property real thinkAt: root.extra.think > 0 ? root.extra.thinkAt : (root.now * 0.55) % 1
        property real listen: root.pose.listen
        property real listenAt: (root.now * 4.2) % (2 * Math.PI)
        property real talk: root.pose.talk
        property real loud: root.loud
        property real melt: root.flying ? root.shown : -1
        property color ink: root.ink
        property color accent: root.accent
        property matrix4x4 rays0: root.rays[0]
        property matrix4x4 rays1: root.rays[1]
        property matrix4x4 rays2: root.rays[2]
        fragmentShader: Qt.resolvedUrl("strixbutler.frag.qsb")
    }
    // The gold dust, there only while it flies
    Loader {
        anchors.centerIn: plate
        active: root.grains.length > 0 || root.turning !== ""
        sourceComponent: Item {
            id: dust
            property int most: 0
            readonly property var grains: root.grains
            onGrainsChanged: lay()
            Component.onCompleted: lay()
            width: plate.width
            height: width
            clip: true
            // Hundreds of them in every frame: they are laid in one go, as a binding for each would cost more than all
            // of the rest
            function lay() {
                most = Math.max(most, grains.length)
                // Called once before they are made, and again when they are
                if (dots.count < most) return
                const unit = plate.width / Butler.BOX, pixel = 1 / Screen.devicePixelRatio
                for (let i = 0; i < most; i++) {
                    const dot = dots.itemAt(i), grain = grains[i]
                    dot.visible = grain !== undefined
                    if (!grain) continue
                    // One thinner than a pixel is a pixel wide and so much weaker
                    const thick = grain.thick * unit, high = Math.max(thick, pixel), wide = grain.long * unit + high - thick, weak = thick / high
                    dot.width = wide
                    dot.height = high
                    dot.radius = high / 2
                    dot.x = (grain.x + Butler.RIM) * unit - wide / 2
                    dot.y = (grain.y + Butler.RIM) * unit - high / 2
                    dot.rotation = grain.angle * 180 / Math.PI
                    dot.color = Theme.alpha(grain.ink ? root.ink : root.accent, grain.light * weak * (grain.long > grain.thick ? 1 : weak))
                }
            }
            Repeater {
                id: dots
                model: dust.most
                Rectangle { antialiasing: true }
            }
        }
    }
}
