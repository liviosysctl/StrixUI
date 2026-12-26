// The parts of the owl of Strix as closed lines, in a box of 200 by 200: what StrixMark draws and its shader turns
// into points. Every line has the same number of points, so that one can become another one.
.pragma library

const COUNT = 128
/// The middle of an eye beside the middle of the box, its height and its radius
const EYE = { dx: 154 / 3, y: 84.135, r: 140 / 3 }
const PUPIL = { r: 0.38 * EYE.r, dy: 0.146 * EYE.r }
/// The lid is a straight line: how steep it falls and how far from the middle of the eye it lies, in radii.
/// Closed it hangs low and nearly level
const LID = { tilt: 28, off: 0.44 }
const AWAKE = { tilt: 20, off: 0.82 }
const CLOSED = { off: -0.7, level: 0.25 }
/// Where the beak begins, its half width and height, and its middle, at which its points begin
const BEAK = { y: 104.67, w: 9.8, h: 49, middle: 129.17 }

function mix(a, b, t) { return a + (b - a) * t }

/// The eye as far as the lid leaves it free, side -1 for the left one and 1 for the right one
function eye(side, open, wide) {
    const tilt = mix(LID.tilt, AWAKE.tilt, wide) * Math.min(1, CLOSED.level + open) * Math.PI / 180
    const off = mix(CLOSED.off, mix(LID.off, AWAKE.off, wide), open)
    // Seen from the middle of the eye the lid lies up and out; the arc goes from one end of it to the other
    const reach = Math.acos(Math.max(-1, Math.min(1, -off))), arc = COUNT - 24, line = []
    const put = (u, v) => line.push(Qt.point(100 + side * (EYE.dx + u * EYE.r), EYE.y + v * EYE.r))
    const at = turn => [Math.sin(tilt + turn), Math.cos(tilt + turn)]
    for (let i = 0; i < arc; i++) put(...at(mix(-reach, reach, i / (arc - 1))))
    const [from, to] = [at(reach), at(-reach)]
    for (let i = 1; i <= COUNT - arc; i++) { const t = i / (COUNT - arc + 1); put(mix(from[0], to[0], t), mix(from[1], to[1], t)) }
    return line
}

function pupil(side) {
    const line = []
    for (let i = 0; i < COUNT; i++) {
        const turn = i / COUNT * 2 * Math.PI
        line.push(Qt.point(100 + side * (EYE.dx + PUPIL.r * Math.sin(turn)), EYE.y + PUPIL.dy + PUPIL.r * Math.cos(turn)))
    }
    return line
}

function beak() {
    const line = [], half = COUNT / 2
    for (let i = 0; i < COUNT; i++) {
        const side = i < half ? 1 : -1, t = i < half ? i / half : (COUNT - i) / half, s = 1 - t
        line.push(Qt.point(100 + side * BEAK.w * 3 * s * t * (1.3 * s + 1.2 * t), BEAK.y + BEAK.h * t * (0.9 * s * s + 1.98 * s * t + t * t)))
    }
    return line
}

const FIXED = { left: pupil(-1), right: pupil(1), beak: beak() }

/// The owl: its parts in the order they lie on each other
function owl(open, wide) {
    return [
        { kind: "ink", line: eye(-1, open, wide) },
        { kind: "ink", line: eye(1, open, wide) },
        { kind: "cut", line: FIXED.left },
        { kind: "cut", line: FIXED.right },
        { kind: "accent", line: FIXED.beak }
    ]
}
