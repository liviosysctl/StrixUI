// The owl of Strix and its signs as closed lines, in a box of 200 by 200: what StrixMark draws and its shader turns
// into points. Every form is made of the same five parts, the two eyes, their pupils and the beak, so any of them can
// bend into any other. In a sign the left eye stays the eye of the owl, and the right one is the thing. A sign may add
// lines, pieces and holes. The forms of the signs are in signs.js, which `cargo strixui build` writes from
// src/logo/signs.json; the owl is worked out here, as its lids move.
.pragma library
.import "signs.js" as Signs

/// The net of the points: how far one is from the next, and a crossing of it in the middle of both eyes
const NET = { pitch: 5.7037, x: 100, y: 84.1352 }
const PARTS = ["left", "leftPupil", "right", "rightPupil", "beak"]
/// How many points a part has while it bends
const COUNT = 128

/// The middle of an eye beside the middle of the box, its height and its radius
const EYE = { dx: 154 / 3, y: 84.1352, r: 140 / 3 }
const PUPIL = { r: 0.38 * EYE.r, dy: 0.146 * EYE.r }
/// The lid is a straight line: how steep it falls and how far from the middle of the eye it lies, in radii.
/// Closed it hangs low and nearly level
const LID = { tilt: 28, off: 0.44 }
const WIDE = { tilt: 20, off: 0.82 }
const CLOSED = { off: -0.7, level: 0.25 }
const BEAK = "M100 104.67C112.74 119.37 111.76 137.01 100 153.67C88.24 137.01 87.26 119.37 100 104.67Z"

function mix(a, b, t) { return a + (b - a) * t }
function within(t) { return Math.max(0, Math.min(1, t)) }
function inOut(t) { t = within(t); return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(2 - 2 * t, 3) / 2 }
/// Out, a little too far and back
function beyond(t, k) { t = within(t) - 1; return t * t * ((k + 1) * t + k) + 1 }

// ---------------------------------------------------------------- lines

/// A path (M L H V C Q A Z, absolute) as the points of its line
function flat(path) {
    const line = []
    let x = 0, y = 0
    const to = (u, v) => { if (!line.length || Math.abs(u - x) + Math.abs(v - y) > 0.001) line.push([u, v]); x = u; y = v }
    for (const step of path.match(/[A-Z][^A-Z]*/g)) {
        const a = (step.match(/-?[\d.]+/g) || []).map(Number), x0 = x, y0 = y
        switch (step[0]) {
        case "M": case "L": for (let i = 0; i < a.length; i += 2) to(a[i], a[i + 1]); break
        case "H": to(a[0], y); break
        case "V": to(x, a[0]); break
        case "Q": for (let i = 1; i <= 16; i++) { const t = i / 16, s = 1 - t; to(s * s * x0 + 2 * s * t * a[0] + t * t * a[2], s * s * y0 + 2 * s * t * a[1] + t * t * a[3]) } break
        case "C": for (let i = 1; i <= 32; i++) { const t = i / 32, s = 1 - t, p = s * s * s, q = 3 * s * s * t, r = 3 * s * t * t, z = t * t * t; to(p * x0 + q * a[0] + r * a[2] + z * a[4], p * y0 + q * a[1] + r * a[3] + z * a[5]) } break
        case "A": { const k = a[0] / a[1]; arc(a[0], a[3] > 0, a[4] > 0, x0, y0 * k, a[5], a[6] * k, (u, v) => to(u, v / k)); break }
        }
    }
    // Closed is closed: the first point is not said again
    const [first, last] = [line[0], line[line.length - 1]]
    if (/Z\s*$/.test(path) && Math.abs(first[0] - last[0]) + Math.abs(first[1] - last[1]) < 0.01) line.pop()
    return line
}
/// An arc of a circle; one of an ellipse is given as a circle, stretched, and squeezed again by `to`
function arc(r, large, sweep, x0, y0, x1, y1, to) {
    const dx = (x1 - x0) / 2, dy = (y1 - y0) / 2, half = Math.sqrt(dx * dx + dy * dy)
    r = Math.max(r, half)
    const h = Math.sqrt(Math.max(0, r * r - half * half)) / half * (large === sweep ? -1 : 1)
    const cx = x0 + dx - dy * h, cy = y0 + dy + dx * h, from = Math.atan2(y0 - cy, x0 - cx)
    let turn = Math.atan2(y1 - cy, x1 - cx) - from
    if (sweep && turn < 0) turn += 2 * Math.PI
    if (!sweep && turn > 0) turn -= 2 * Math.PI
    const steps = Math.max(2, Math.ceil(Math.abs(turn) / 0.05))
    for (let i = 1; i < steps; i++) to(cx + r * Math.cos(from + turn * i / steps), cy + r * Math.sin(from + turn * i / steps))
    to(x1, y1)
}
/// The middle of a line, weighed by its length
function middle(line) {
    let x = 0, y = 0, all = 0
    for (let i = 0; i < line.length; i++) {
        const p = line[i], q = line[(i + 1) % line.length], l = Math.hypot(q[0] - p[0], q[1] - p[1])
        x += (p[0] + q[0]) / 2 * l; y += (p[1] + q[1]) / 2 * l; all += l
    }
    return all > 0 ? [x / all, y / all] : line[0]
}
/// A closed line in COUNT points, evenly along it, beginning at its top and going clockwise, so that two of them can
/// be mixed point by point. A corner takes the nearest point for itself and stays sharp
function even(line) {
    const n = line.length
    let area = 0
    for (let i = 0; i < n; i++) { const p = line[i], q = line[(i + 1) % n]; area += p[0] * q[1] - q[0] * p[1] }
    if (area < 0) line = line.slice().reverse()
    const [cx, cy] = middle(line), at = [0]
    for (let i = 0; i < n; i++) { const p = line[i], q = line[(i + 1) % n]; at.push(at[i] + Math.hypot(q[0] - p[0], q[1] - p[1])) }
    const all = at[n]
    // Where it passes straight above its middle, the highest place if there are several
    let start = 0, high = Infinity
    for (let i = 0; i < n; i++) {
        const p = line[i], q = line[(i + 1) % n], u = p[0] - cx, v = q[0] - cx
        if (u > 0 === v > 0) continue
        const t = u / (u - v), y = mix(p[1], q[1], t)
        if (y < high) { high = y; start = at[i] + t * (at[i + 1] - at[i]) }
    }
    const out = []
    for (let i = 0, k = 0, before = -1; i < COUNT; i++) {
        const s = (start + i / COUNT * all) % all
        if (s < before) k = 0
        before = s
        while (k < n - 1 && at[k + 1] < s) k++
        const p = line[k], q = line[(k + 1) % n], t = at[k + 1] > at[k] ? (s - at[k]) / (at[k + 1] - at[k]) : 0
        out.push([mix(p[0], q[0], t), mix(p[1], q[1], t)])
    }
    const taken = {}
    for (let i = 0; i < n; i++) {
        const o = line[(i + n - 1) % n], p = line[i], q = line[(i + 1) % n]
        const ax = p[0] - o[0], ay = p[1] - o[1], bx = q[0] - p[0], by = q[1] - p[1]
        if (Math.abs(Math.atan2(ax * by - ay * bx, ax * bx + ay * by)) < 0.3) continue
        const place = ((at[i] - start) / all * COUNT + COUNT) % COUNT
        let k = Math.round(place) % COUNT
        if (taken[k]) k = (k + (place > k ? 1 : COUNT - 1)) % COUNT
        if (!taken[k]) { taken[k] = true; out[k] = p }
    }
    return out
}
function between(a, b, t) { return t <= 0 ? a : t >= 1 ? b : a.map((p, i) => [mix(p[0], b[i][0], t), mix(p[1], b[i][1], t)]) }
/// Larger or smaller, seen from a place
function grown(line, from, size) { return size === 1 ? line : line.map(p => [from[0] + (p[0] - from[0]) * size, from[1] + (p[1] - from[1]) * size]) }
/// The first part of an open line
function begun(line, share) {
    if (share >= 1) return line
    let left = 0
    for (let i = 1; i < line.length; i++) left += Math.hypot(line[i][0] - line[i - 1][0], line[i][1] - line[i - 1][1])
    left *= share
    const out = [line[0]]
    for (let i = 1; i < line.length && left > 0; i++) {
        const p = line[i - 1], q = line[i], l = Math.hypot(q[0] - p[0], q[1] - p[1]), t = Math.min(1, left / l)
        out.push([mix(p[0], q[0], t), mix(p[1], q[1], t)])
        left -= l
    }
    return out
}
/// Moved: [right, down, turned, around x, y, sized, sized in its height]
function moved(line, by) {
    if (!by) return line
    const [dx, dy, turn = 0, x = 0, y = 0, wide = 1, high = wide] = by, c = Math.cos(turn), s = Math.sin(turn)
    return line.map(p => { const u = (p[0] - x) * wide, v = (p[1] - y) * high; return [x + u * c - v * s + dx, y + u * s + v * c + dy] })
}

// ---------------------------------------------------------------- forms

/// How high the owl is for its width. A sign needs a square, unless all of it lies where the owl does
const FLAT = 1 / 1.72
const FORMS = {}
let pupils = null

function ring(x, y, r) { return flat(`M${x} ${y - r}A${r} ${r} 0 1 1 ${x} ${y + r}A${r} ${r} 0 1 1 ${x} ${y - r}Z`) }
/// The owl as its lids stand: open 0 asleep to 1 awake, wide 0 to 1
function owl(open, wide) {
    if (!pupils) {
        const pupil = side => ring(100 + side * EYE.dx, EYE.y + PUPIL.dy, PUPIL.r)
        pupils = { leftPupil: pupil(-1), rightPupil: pupil(1), beak: flat(BEAK) }
    }
    const lid = {
        tilt: mix(LID.tilt, WIDE.tilt, wide) * Math.min(1, CLOSED.level + open),
        off: Math.min(0.999, mix(CLOSED.off, mix(LID.off, WIDE.off, wide), open))
    }
    // The arc that is left of an eye, from one end of the lid to the other; seen from its middle the lid lies up and out
    const eye = side => {
        const reach = Math.acos(-lid.off), tilt = lid.tilt * Math.PI / 180, steps = Math.ceil(reach / 0.025), line = []
        for (let i = -steps; i <= steps; i++) {
            const a = tilt + reach * i / steps
            line.push([100 + side * (EYE.dx + EYE.r * Math.sin(a)), EYE.y + EYE.r * Math.cos(a)])
        }
        return line
    }
    return {
        sharp: { left: eye(-1), leftPupil: pupils.leftPupil, right: eye(1), rightPupil: pupils.rightPupil, beak: pupils.beak },
        roomLeft: 0, roomBeak: 0, fade: 0.66, high: FLAT, lines: [], pieces: [], holes: []
    }
}
/// The owl between two forms, when it blinks: its lids shut, its pupils gone below them
const asleep = owl(0, 0)
asleep.sharp = Object.assign({}, asleep.sharp, { leftPupil: ring(100 - EYE.dx, EYE.y + 24, 0.1), rightPupil: ring(100 + EYE.dx, EYE.y + 24, 0.1) })

/// A sign by its name, or nothing where there is none of that name
function sign(name) {
    const s = Signs.SIGNS[name]
    if (!s) return null
    if (FORMS[name]) return FORMS[name]
    const sharp = {}, closed = (d, from) => { const line = flat(d); return { line: line, from: from || middle(line) } }
    for (const part of PARTS) sharp[part] = flat(s[part])
    const low = PARTS.every(part => sharp[part].every(p => Math.abs(p[1] - 100) <= 100 * FLAT + 0.5)) && !s.lines && !s.pieces
    return FORMS[name] = {
        sharp: sharp, roomLeft: s.roomLeft || 0, roomBeak: s.roomBeak || 0, fade: 0.52, high: low ? FLAT : 1,
        lines: (s.lines || []).map(l => ({ line: flat(l.d), width: l.width })),
        pieces: (s.pieces || []).map(d => closed(d)),
        holes: (s.holes || []).map(d => closed(d, s.holesFrom))
    }
}
function isSign(name) { return !!Signs.SIGNS[name] }
function form(name, open, wide) { return sign(name) || owl(open, wide) }
/// Its parts, to be mixed
function parts(of) {
    if (!of.even) { of.even = {}; for (const part of PARTS) of.even[part] = even(of.sharp[part]) }
    return of.even
}

// ---------------------------------------------------------------- moving

/// The beak goes first, the eyes follow, and what grows out of them comes last
const WHEN = { beak: [0, 0.72], left: [0.08, 0.84], leftPupil: [0.1, 0.86], right: [0.16, 0.92], rightPupil: [0.18, 0.94] }

/// How a form stands, still
function still(of) { return { of: of, even: null, roomLeft: of.roomLeft, roomBeak: of.roomBeak, fade: of.fade, high: of.high, more: [{ of: of, size: 1 }], away: 0 } }
/// How it stands on the way from one state to a form
function bent(from, to, t) {
    if (t <= 0) return from
    if (t >= 1) return still(to)
    const a = from.even || parts(from.of), z = parts(to), now = {}, half = inOut(t)
    for (const part of PARTS) now[part] = between(a[part], z[part], beyond((t - WHEN[part][0]) / (WHEN[part][1] - WHEN[part][0]), 1.1))
    // What was there goes, what is to come grows; one that comes back goes on from where it is
    const more = []
    let had = 0
    for (const m of from.more) { if (m.of === to) had = m.size; else more.push({ of: m.of, size: m.size * (1 - inOut(t / 0.5)), act: m.act }) }
    more.push({ of: to, size: mix(had, 1, inOut((t - 0.34) / 0.6)) })
    return {
        of: null, even: now, fade: mix(from.fade, to.fade, half),
        roomLeft: mix(from.roomLeft, to.roomLeft, half), roomBeak: mix(from.roomBeak, to.roomBeak, half),
        high: mix(from.high, to.high, half), more: more.filter(m => m.size > 0.01), away: 0
    }
}
/// The three ways: `bend`, `points` (the line leaves to the left, and the form changes while all of it is points) and
/// `blink` (the lids close and open as something else). `away` is how far the line has left
function on(way, from, to, t) {
    if (t >= 1) return still(to)
    if (way === "points") {
        const at = Object.assign({}, bent(from, to, within((t - 0.16) / 0.68)))
        at.away = t < 0.5 ? mix(from.away, 1, inOut(t / 0.3)) : 1 - inOut((t - 0.7) / 0.3)
        return at
    }
    const at = way !== "blink" ? bent(from, to, t)
             : t < 0.3 ? bent(from, asleep, inOut(t / 0.3) * 0.999) : bent(still(asleep), to, (t - 0.3) / 0.7)
    return from.away > 0 ? Object.assign({}, at, { away: from.away * (1 - inOut(t / 0.3)) }) : at
}
/// As it stands in this moment, gesture and all, to go on from
function held(at, act) {
    const now = {}
    for (const part of PARTS) now[part] = even(place(at, part, act))
    return Object.assign({}, at, { of: null, even: now, more: at.more.map(m => ({ of: m.of, size: m.size, act: act || m.act })) })
}

// ---------------------------------------------------------------- gestures

const wave = (u, k) => Math.sin(u * Math.PI * 2 * k) * Math.pow(1 - u, 1.4)
const hop = u => Math.sin(within(u) * Math.PI)
const look = u => Math.sin(u * Math.PI * 2) * (1 - u * 0.3)

/// What a form does once when it is there, u from 0 to 1: how its parts are moved. All of it ends where it began. The
/// eye stays calm while the thing moves, as an owl holds its head still
const ACTS = {
    "": u => ({ leftPupil: [look(u) * 7, 0], rightPupil: [look(u) * 7, 0] }),
    "start": u => ({ all: [0, wave(u, 1.5) * 4] }),
    "login": u => ({ rightPupil: [look(u) * 7, 0] }),
    "locked": u => ({ beak: [0, u < 0.4 ? -7 * inOut(u / 0.4) : -7 * (1 - beyond((u - 0.4) / 0.35, 5))] }),
    "terminal": u => ({ beak: (u * 3) % 1 > 0.5 && u < 0.99 ? [0, 0, 0, 173, 149, 0.001] : null }),
    "homelab": u => ({ leftPupil: [look(u) * 5, 0], beak: [0, 0, 0, 114, 66, 1 - 0.75 * hop(u), 1] }),
    "git": u => ({ beak: [0, 0, 0, 178, 62, 1 + 0.22 * hop(u * 2) + 0.14 * hop(u * 2 - 1)] }),
    "backup": u => { const back = [0, 0, -2 * Math.PI * inOut(u), 106, 100]; return { right: back, rightPupil: back, holes: back, beak: back } },
    "update": u => ({ right: [0, u < 0.3 ? 12 * inOut(u / 0.3) : 12 * (1 - beyond((u - 0.3) / 0.5, 5))], beak: [0, 0, 0, 149, 173, 1 - 0.25 * hop(u * 1.4), 1] }),
    "settings": u => { const round = [0, 0, 2 * Math.PI * inOut(u), 100, 100]; return { right: round, rightPupil: round, beak: round } },
    "search": u => { const a = u * 2 * Math.PI, w = Math.sin(u * Math.PI), up = (Math.cos(a) - 1) * w; return { all: [Math.sin(a) * 11 * w, 7 * up], leftPupil: [Math.sin(a) * 15 * w, 9 * up] } },
    "files": u => ({ leftPupil: [look(u) * 5, 0], beak: [0, 0, 0, 118, 58, 1 - 0.55 * hop(u * 1.3)] }),
    "albums": u => { const down = [0, 78 * (u < 0.35 ? inOut(u / 0.35) : 1 - beyond((u - 0.35) / 0.65, 0.5))]; return { left: down, leftPupil: down } },
    "network": u => {
        const pulse = from => 0.09 * hop((u - from) / 0.28) + 0.09 * hop((u - from - 0.45) / 0.28), bow = size => [0, 0, 0, 100, 150, size]
        return { beak: bow(1 + pulse(0.05)), right: bow(1 + pulse(0.18) - 0.02 * hop((u - 0.18) / 0.28)) }
    },
    "music": u => {
        const beat = (k, p) => 1 - 0.3 * Math.abs(Math.sin(u * Math.PI * k + p) - Math.sin(p)) * Math.pow(Math.max(0, Math.sin(u * Math.PI)), 0.4)
        return { right: [0, 0, 0, 117, 100, 1, beat(4, 0.4)], beak: [0, 0, 0, 147, 100, 1, 1 + 0.7 * Math.abs(Math.sin(u * Math.PI * 3)) * (1 - u * 0.4)], pieces: [0, 0, 0, 177, 100, 1, beat(5, 1)] }
    },
    "notifications": u => { const a = wave(u, 2.5) * 0.13, bell = [0, 0, a, 100, 20]; return { right: bell, rightPupil: bell, beak: [0, 0, a * 2, 100, 20] } },
    "passwords": u => { const key = [0, 0, u < 0.5 ? 0.5 * inOut(u * 2) : 0.5 * (1 - beyond((u - 0.5) * 2, 2)), 56, 92]; return { right: key, beak: key } },
    "power": u => ({ beak: [0, u < 0.35 ? 12 * inOut(u / 0.35) : 12 * (1 - beyond((u - 0.35) / 0.4, 3))] })
}
function act(name, u) { const f = ACTS[isSign(name) ? name : ""]; return f ? f(u) : null }

// ---------------------------------------------------------------- drawing

/// A part as it stands, with the gesture that moves it
function place(at, part, act) { return moved(at.of ? at.of.sharp[part] : at.even[part], act && (act[part] || act.all)) }
/// The whole drawing as things to be drawn one over the other, in the same order for every form, so that nothing
/// changes its place on the way: a line, filled, and `stroke` wide along it. Ink is red, accent green, and black takes
/// away what lies below
function draw(at, act) {
    const out = [], INK = "#ff0000", ACCENT = "#00ff00", CUT = "#000000", NONE = "transparent"
    const put = (line, fill, stroke, width) => { if (line.length > 1) out.push({ line: line.map(p => Qt.point(p[0], p[1])), fill: fill, stroke: stroke || NONE, width: width || 0 }) }
    // A part that lies on top, and the room it keeps free around it
    const top = (line, colour, room) => { if (room > 0.1) put(line.concat([line[0], line[1]]), CUT, CUT, 2 * room); put(line, colour) }
    const [left, leftPupil, right, rightPupil, beak] = PARTS.map(part => place(at, part, act))
    const by = (more, what) => { const a = more.act || act; return a && (a[what] || a.all) }

    for (const m of at.more) for (const l of m.of.lines) put(moved(begun(l.line, m.size), by(m, "lines")), NONE, INK, l.width)
    put(right, INK)
    put(rightPupil, CUT)
    for (const m of at.more) {
        for (const p of m.of.pieces) put(moved(grown(p.line, p.from, m.size), by(m, "pieces")), INK)
        for (const h of m.of.holes) put(moved(grown(h.line, h.from, m.size), by(m, "holes")), CUT)
    }
    top(left, INK, at.roomLeft)
    put(leftPupil, CUT)
    top(beak, ACCENT, at.roomBeak)
    return out
}
