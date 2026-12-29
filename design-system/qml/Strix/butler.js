// The butler as closed lines, in the box of the owl, 200 by 200 with a rim of 36 around it for what flies: what
// StrixButler draws and its shaders turn into points. Whole on the left of the middle, the same form as points on the
// right. Every part of the butler is a part of the owl: the brim becomes its ears, the monocle its eye, and the beak
// grows out of the moustache. The lines are in butlerform.js, which `cargo strixui build` writes from
// src/logo/butler.json; the eyes are worked out here, as their lids move.
// Times are in seconds, `u` is how far a change is, 0 the butler and 1 the owl.
.pragma library
.import "mark.js" as Mark
.import "butlerform.js" as Drawn

const RIM = 36, BOX = 200 + 2 * RIM
const NET = Mark.NET
/// The glass, and the eye it becomes
const GLASS = { x: 66, y: 129 }
/// The net on the right side, a cell for every point. Below 80 pixels it is half as wide again
const CELLS = { columns: 24, rows: 48 }
const TAU = 2 * Math.PI

function mix(a, b, t) { return a + (b - a) * t }
function within(v, low = 0, high = 1) { return Math.max(low, Math.min(high, v)) }
/// How far something is that begins and ends at these moments
function part(u, from, to) { return within((u - from) / (to - from)) }
function soft(v) { v = within(v); return v * v * (3 - 2 * v) }
/// There and back: comes from a to b, goes from c to d
function visit(u, a, b, c, d) { return soft((u - a) / (b - a)) * (1 - soft((u - c) / (d - c))) }
const out = v => 1 - Math.pow(1 - v, 3)
const inOut = v => v < 0.5 ? 4 * v * v * v : 1 - Math.pow(2 - 2 * v, 3) / 2
const beyond = (v, k) => 1 + (k + 1) * Math.pow(v - 1, 3) + k * Math.pow(v - 1, 2)
/// Draws back first, and goes a little too far
const sway = (v, c) => { const k = c * 1.525; return v < 0.5 ? Math.pow(2 * v, 2) * ((k + 1) * 2 * v - k) / 2 : (Math.pow(2 * v - 2, 2) * ((k + 1) * (2 * v - 2) + k) + 2) / 2 }
/// Swings past its place and comes to rest
const spring = (v, n = 2.2, h = 4.6) => v <= 0 ? 0 : v >= 1 ? 1 : 1 - Math.cos(v * Math.PI * n) * Math.exp(-h * v) * (1 - v)
/// Lands, and gives a little
const lands = (u, at, lasts) => { const v = (u - at) / lasts; return v < 0 || v > 1 ? 1 : 1 - 0.15 * Math.sin(v * Math.PI * 2.5) * Math.pow(1 - v, 1.5) }
/// The same number always gives the same chance
const chance = n => { const h = Math.sin(n * 127.1) * 43758.5453; return h - Math.floor(h) }

// ---------------------------------------------------------------- lines

const lines = {}
/// An open path in `count` points, evenly along it, so that two of them can be mixed point by point
function even(path, count = 120) {
    if (lines[path]) return lines[path]
    const line = Mark.flat(path), at = [0], points = []
    for (let i = 1; i < line.length; i++) at.push(at[i - 1] + Math.hypot(line[i][0] - line[i - 1][0], line[i][1] - line[i - 1][1]))
    for (let i = 0, k = 0; i < count; i++) {
        const s = at[at.length - 1] * i / (count - 1)
        while (k < line.length - 2 && at[k + 1] < s) k++
        const t = (s - at[k]) / (at[k + 1] - at[k])
        points.push([mix(line[k][0], line[k + 1][0], t), mix(line[k][1], line[k + 1][1], t)])
    }
    return lines[path] = points
}
function between(a, b, t) { return a.map((p, i) => [mix(p[0], b[i][0], t), mix(p[1], b[i][1], t)]) }
/// The other side, going round the same way as this one
function mirrored(line) { return line.map(p => [200 - p[0], p[1]]).reverse() }
function turned(line, angle, x, y) {
    const c = Math.cos(angle), s = Math.sin(angle)
    return line.map(p => [x + (p[0] - x) * c - (p[1] - y) * s, y + (p[0] - x) * s + (p[1] - y) * c])
}
function ring(x, y, r) { return Array.from({ length: 96 }, (_, i) => [x + r * Math.cos(TAU * i / 96), y + r * Math.sin(TAU * i / 96)]) }
/// An eye under its lid, a straight line: `off` is how far from the middle it lies, in radii. 1 is a whole disc, 0.44
/// the owl awake, below 0 nearly shut
function eye(x, y, r, tilt, off) {
    const o = Math.asin(within(off, -0.999, 1)), c = Math.cos(tilt), s = Math.sin(tilt)
    return Array.from({ length: 96 }, (_, i) => { const a = -o + (Math.PI + 2 * o) * i / 95, u = r * Math.cos(a), v = r * Math.sin(a); return [x + u * c - v * s, y + u * s + v * c] })
}

// ---------------------------------------------------------------- drawing

/// Ink is red, accent green, and black takes away what lies below
const INK = "#ff0000", ACCENT = "#00ff00", CUT = "#000000"
const PAINT = { ink: INK, accent: ACCENT }
const as = (line, map) => (map ? line.map(p => map(p[0], p[1])) : line).map(p => Qt.point(p[0], p[1]))
/// A thing to be drawn: closed lines, filled; or lines with a width, along them
function fill(to, paint, some, map) { to.push({ fill: paint, stroke: "transparent", width: 0, lines: some.map(l => as(l, map)) }) }
function stroke(to, paint, line, width, map, closed) { const l = as(line, map); if (closed) l.push(l[0]); to.push({ fill: "transparent", stroke: paint, width: width, lines: [l] }) }
/// Free room around a closed line
function clear(to, line, room, map) { stroke(to, CUT, line, 2 * room, map, true) }

/// The hat, v 0 the bowler, 1 its brim swung up into the ears of the owl. It stands on the middle of its brim
function hat(to, v, by) {
    const { x = 100, y = 107, size = 1, tilt = 0, flat = 1, room = 0 } = by || {}, c = Math.cos(tilt), s = Math.sin(tilt)
    const map = (px, py) => [x + size * ((px - 100) * c - (py - 60) * s), y + size * flat * ((px - 100) * s + (py - 60) * c - 47)]
    const both = line => [line, mirrored(line)]
    if (room > 0.05) {
        const brim = between(even(Drawn.FORM.hat[2].butler), even(Drawn.FORM.hat[2].owl), v), side = mix(-60, 30, within(v)), low = mix(76, 47, v)
        fill(to, CUT, both(brim), map)
        fill(to, CUT, both([[100, mix(93, 90, v)], [mix(13, 30, v), low], [side, low], [side, -60], [100, -60]]), map)
        for (const line of both(brim)) stroke(to, CUT, line, 2 * room * size, map)
    }
    for (const piece of Drawn.FORM.hat) fill(to, PAINT[piece.paint], both(between(even(piece.butler), even(piece.owl), v)), map)
}
/// Both eyes. left and right say how far each has become the eye of the owl. `lids` are those of the left and of the
/// right one, apart, as the points are mixed from an open eye and a shut one
function eyes(to, by) {
    const { left = 0, right = 0, lids = [0, 0], map, down = 0, look = 0 } = by, slant = 26 * Math.PI / 180
    const x = mix(GLASS.x, 55, left), y = mix(GLASS.y, 118, left) + down, l = within(left), r = within(right), shut = lids[0] * (1 - l), shutOwl = lids[0] * l
    if (left < 0.5) fill(to, CUT, [eye(x, y, mix(21.5, 38, left) + 1.5, 0, 1)], map)
    fill(to, INK, [eye(x, y, mix(21.5, 38, left), 0, 1)], map)
    fill(to, CUT, [eye(x, y, mix(16.5, 33, left), 0, 1)], map)
    fill(to, INK, [eye(x, y, mix(10, 28, left), mix(0.1, slant, left) * (1 - shutOwl * 0.6), mix(0.3, 1, left) - 1.15 * shut - 1.75 * shutOwl)], map)
    const pupil = (cx, cy, radius) => { if (radius > 0.05) fill(to, CUT, [eye(cx, cy, radius, 0, 1)], map) }
    pupil(x + look, y, left > 0.02 ? 11 * left * (1 - lids[0]) : 0)
    const X = mix(134, 145, right), Y = mix(129, 118, right) + down
    fill(to, INK, [eye(X, Y, mix(12, 38, right), mix(-0.1, -slant, right) * (1 - lids[1] * r * 0.6), mix(0.3, 0.7, right) - lids[1] * mix(1.15, 1.45, right))], map)
    pupil(X + look, Y, right > 0.02 ? 14 * right * (1 - lids[1]) : 0)
}
/// The moustache, `owl` 0 to 1 below the beak; its two halves beat like wings
function moustache(to, by) {
    const { owl = 0, beat = 0, up = 0, map, down = 0 } = by || {}
    const half = turned(even(Drawn.FORM.moustache), beat, 100, 163).map(p => [mix(p[0], 27 + 0.73 * p[0], owl), mix(p[1], 46 + 0.73 * p[1], owl) + up + down]), other = mirrored(half)
    if (owl > 0.5) for (const line of [half, other]) clear(to, line, 7 * (owl - 0.5), map)
    fill(to, INK, [half], map)
    fill(to, INK, [other], map)
}
function beak(to, by) {
    const { beak: grown = 1, map, down = 0 } = by || {}
    if (grown < 0.03) return
    const half = even(Drawn.FORM.beak).map(p => [100 + (p[0] - 100) * grown, 154 + (p[1] - 154) * grown + down]), whole = half.concat(mirrored(half))
    clear(to, whole, 4 * within(grown), map)
    fill(to, ACCENT, [whole], map)
}
function cord(to, owl, map) { stroke(to, INK, between(even(Drawn.FORM.cord.butler, 40), even(Drawn.FORM.cord.owl, 40), owl), 2.4, map) }

function owlParts(to, by, v = 1, hatBy = {}) {
    cord(to, 1, by.map)
    eyes(to, Object.assign({ left: 1, right: 1 }, by))
    hat(to, v, Object.assign({ room: 5 }, hatBy))
    moustache(to, Object.assign({ owl: 1 }, by))
    beak(to, by)
}
/// The owl that is made of the butler, as it stands
function owl(lids) { const to = []; owlParts(to, { lids: lids }); return to }

/// The butler as he stands or holds himself. `at` is a pose (below); its `all` is not in here
function butler(at, lids) {
    const to = [], low = at.hatUp < 0
    const worn = () => {
        const c = Math.cos(at.hatTurn), s = Math.sin(at.hatTurn), map = (x, y) => [100 + at.hatSide + (x - 100) * c - (y - 95) * s, 95 - at.hatUp + (x - 100) * s + (y - 95) * c]
        if (low) { const over = Mark.flat(Drawn.FORM.hatOver); clear(to, over, 4, map); fill(to, CUT, [over], map) }
        for (const piece of Drawn.FORM.hat) { const line = even(piece.butler); fill(to, PAINT[piece.paint], [line, mirrored(line)], map) }
    }
    if (!low) worn()
    moustache(to)
    // The glass falls out of his eye on its cord
    const f = at.glassOut, w = at.glassSwing, x = GLASS.x - 44 * f + w, y = GLASS.y + 40 * f, r = 19 - 3 * f
    const lidded = (cx, cy, radius, tilt, lid) => fill(to, INK, [eye(cx, cy, radius, tilt, 0.3 + 0.75 * at.wide - 1.15 * lid)])
    stroke(to, INK, Mark.flat(`M${x - 19 + 12 * f} ${y + 7 + 8 * f}C${35 - 12 * f + w} ${152 + 42 * f} ${36 - 2 * f} ${172 + 26 * f} 50 ${192 + 4 * f}`), 2.4)
    if (f < 0.05) fill(to, CUT, [ring(GLASS.x, GLASS.y, 23)])
    lidded(GLASS.x + at.lookX, GLASS.y + at.lookY, 10 + 2 * f, 0.1, lids[0])
    stroke(to, INK, ring(x, y, r), 5, null, true)
    if (at.glint > 0 && at.glint < 1) {
        // A streak of light that runs over the glass and stays inside of it
        const inside = r - 4, reach = 0.998 * inside, middle = -26 + 52 * at.glint, left = [], right = []
        for (let i = 0; i <= 24; i++) {
            const v = mix(-reach, reach, i / 24), edge = Math.sqrt(inside * inside - v * v), mid = middle - v / 4
            left.push([x + within(mid - 3.09, -edge, edge), y + v])
            right.push([x + within(mid + 3.09, -edge, edge), y + v])
        }
        fill(to, Qt.rgba(1, 0, 0, Math.sin(at.glint * Math.PI) * 0.75), [left.concat(right.reverse())])
    }
    lidded(134 + at.lookX, 129 + at.lookY, 12, -0.1, lids[1])
    if (low) worn()
    return to
}

// ---------------------------------------------------------------- how he holds himself

/// Everything that moves in him while he stands: the hat (up, to the side, turned), all of him as he bows (to the side,
/// down, turned, how high), the glass (how far out, how far it swings), where he looks, how wide his eyes are, the
/// lids, the streak of light, and how strongly the points breathe, think, listen and talk
const REST = {
    hatUp: 0, hatSide: 0, hatTurn: 0, allSide: 0, allDown: 0, allTurn: 0, allHigh: 1, glassOut: 0, glassSwing: 0, lookX: 0, lookY: 0, wide: 0,
    lid: 0, glint: 0, breath: 0, think: 0, listen: 0, talk: 0
}
/// What the form of him hangs on; the rest of a pose only changes the points
const FORM = ["hatUp", "hatSide", "hatTurn", "glassOut", "glassSwing", "lookX", "lookY", "wide", "lid", "glint"]
function pose(some) { return Object.assign({}, REST, some) }
function mixed(a, b, t) { const now = {}; for (const key in REST) now[key] = mix(a[key], b[key], t); return now }
function stands(at) { return FORM.every(key => at[key] === 0) && at.allSide === 0 && at.allDown === 0 && at.allTurn === 0 && at.allHigh === 1 }

/// A mood he does once, and how long it takes
const LASTS = { greeting: 2.2, done: 2, fault: 4.7 }
/// He falls asleep in this time
const DOZE = 1.1
/// He moves in this mood, `u` seconds after it began. Without points nothing goes on in a mood that lasts
function lively(mood, u, breathes, small) { return mood === "rest" ? breathes : mood in LASTS ? true : mood === "asleep" ? breathes || u < DOZE : !small || breathes || u < DOZE }
const wink = t => visit(t % 5.7, 5.2, 5.3, 5.36, 5.5)
const winkTalking = t => { const u = t % 5.3; return u > 4.9 && u < 5.2 ? Math.sin((u - 4.9) / 0.3 * Math.PI) : 0 }
/// u is the time in the mood, t any clock that runs on
const POSES = {
    rest: (u, t, breathes) => breathes ? pose({ breath: 1, lid: wink(t), glint: part(t % 9, 7.4, 8.3) % 1 }) : REST,
    greeting: u => { const e = visit(u, 0.2, 0.8, 1.5, 2.2); return pose({ breath: 0.5, hatUp: 13 * e, hatSide: 13 * e, hatTurn: 0.24 * e, allDown: 9 * e, lid: visit(u, 0.7, 0.9, 1.4, 1.6) }) },
    listening: (u, t) => pose({ listen: 1, wide: 0.6 * soft(u * 3), lid: 0.9 * wink(t) }),
    thinking: (u, t) => { const e = soft(u * 2.5); return pose({ think: e, lookX: 3 * e, lookY: -4 * e, lid: wink(t) }) },
    talking: (u, t) => pose({ breath: 1, talk: 1, lid: winkTalking(t) }),
    done: u => { const e = visit(u, 0.2, 0.8, 1.3, 2); return pose({ breath: 0.5, allDown: 13 * e, allTurn: -0.07 * e, allHigh: 1 - 0.09 * e, lid: e }) },
    fault: u => {
        const fallen = u < 0.25 ? 0 : u < 0.6 ? Math.pow((u - 0.25) / 0.35, 2) : 1 - soft((u - 3.7) / 0.8), swing = u > 0.6 && u < 3.8 ? Math.sin((u - 0.6) * 7) * 7 * Math.exp(-(u - 0.6) * 1.1) : 0
        return pose({ breath: 0.4, glassOut: fallen, glassSwing: swing, wide: visit(u, 0.3, 0.45, 3.4, 4), lid: visit(u, 4.3, 4.4, 4.5, 4.7) })
    },
    asleep: (u, t, breathes) => { const e = soft(u / DOZE); return pose({ breath: breathes ? 1.6 * e : 0, lid: e, hatUp: -17 * e - 0.01, hatTurn: -0.07 * e, allDown: breathes ? 1.6 * Math.sin(t * 1.1) * e : 0 }) }
}
function known(mood) { return POSES[mood] ? mood : "rest" }
/// The mood as one picture, where nothing is to move
function still(mood) {
    if (LASTS[mood] && mood !== "fault") return REST
    return mood === "fault" ? pose({ glassOut: 1, wide: 1 }) : Object.assign({}, POSES[mood](100, 1, false), { breath: 0, think: 0, listen: 0 })
}
function owlPose(t, breathes) { return breathes ? pose({ breath: 1, lid: winkTalking(t) }) : REST }

// ---------------------------------------------------------------- the butler becomes the owl, and back

/// The ways, and how long each takes
const WAYS = { swing: 1.9, turn: 2.1, trick: 2.5 }
/// One of the ways out of the bag, `bag` being what is left in it: each comes once, then all go in again, and the one
/// that was last does not come first
function draw(bag, last) {
    const names = Object.keys(WAYS)
    while (!bag.length || (bag.length === names.length && bag[0] === last)) bag = names.map(name => [Math.random(), name]).sort((a, b) => a[0] - b[0]).map(n => n[1])
    return bag
}

const CHANGES = {
    // The moustache beats twice like wings, then the brim snaps up into the ears and the glass opens into the eye
    swing: u => {
        const to = [], v = -0.16 * Math.sin(part(u, 0.06, 0.36) * Math.PI) + spring(part(u, 0.34, 0.86)), beats = part(u, 0.04, 0.36)
        const lid = within(Math.sin(part(u, 0.9, 0.985) * Math.PI) + 0.7 * Math.sin(part(u, 0.24, 0.4) * Math.PI))
        const by = {
            left: spring(part(u, 0.36, 0.84), 2, 5), right: spring(part(u, 0.4, 0.88), 2, 5), owl: inOut(part(u, 0.34, 0.54)), beak: spring(part(u, 0.46, 0.86), 2, 5),
            lids: [lid, lid], beat: Math.sin(beats * TAU * 2) * 0.46 * Math.sin(beats * Math.PI), up: -8 * Math.sin(beats * Math.PI), look: 4 * Math.sin(part(u, 0.62, 0.92) * TAU)
        }
        const y = 107 + 8 * Math.sin(part(u, 0.06, 0.36) * Math.PI) - 7 * Math.sin(part(u, 0.34, 0.6) * Math.PI)
        cord(to, by.left)
        if (by.owl < 0.5) { hat(to, v, { y: y }); moustache(to, by); eyes(to, by); hat(to, v, { y: y, room: 5 * within(v) }) }
        else { eyes(to, by); hat(to, v, { y: y, room: 5 }); moustache(to, by) }
        beak(to, by)
        return { pieces: to }
    },
    // The head turns as only owls can: away, for a moment nothing but the hat, and round comes the owl
    turn: u => {
        const to = [], way = q => -TAU * sway(part(q, 0.02, 0.66), 0.5), th = way(u), pace = Math.abs(way(u + 0.008) - way(u - 0.008)) / 0.016 / 20
        const round = by => (x, y) => [100 + 90 * Math.sin(within(Math.asin(within((x - 100) / 90, -1, 1)) + by, -Math.PI / 2, Math.PI / 2)), y]
        const tilted = { tilt: -0.11 * Math.sin(part(u, 0.05, 0.6) * Math.PI) }, lid = 0.7 * soft(part(u, 0.05, 0.16)), shut = Math.sin(part(u, 0.88, 0.97) * Math.PI)
        if (th < 2.8 - TAU) owlParts(to, { map: round(th + TAU), lids: [shut, shut] }, spring(part(u, 0.54, 0.96)), tilted)
        else {
            hat(to, 0, tilted)
            if (th > -2.8) { const map = round(th); cord(to, 0, map); moustache(to, { map: map }); eyes(to, { map: map, lids: [lid, lid] }) }
        }
        return { pieces: to, smear: within(pace - 0.15) * 0.9 }
    },
    // The old trick: the hat falls over all of it, wobbles twice, goes up again, and there sits the owl
    trick: u => {
        const to = [], fall = Math.pow(part(u, 0.04, 0.24), 3), up = beyond(part(u, 0.56, 0.76), 1.1), z = part(u, 0.3, 0.54), v = spring(part(u, 0.66, 0.98)), shut = Math.sin(part(u, 0.9, 0.97) * Math.PI)
        const size = u < 0.56 ? mix(1, 1.18, fall) : mix(1.18, 1, within(up)), hop = -8 * Math.abs(Math.sin(z * TAU)) * Math.sin(z * Math.PI)
        const by = { y: (u < 0.56 ? mix(107, 197, fall) : mix(197, 107, up)) + hop, size: size, tilt: Math.sin(z * TAU * 2) * 0.11 * Math.sin(z * Math.PI), flat: u < 0.5 ? lands(u, 0.24, 0.12) : 1 }
        const hide = () => fill(to, CUT, [Mark.flat(Drawn.FORM.hatHides)], (x, y) => [100 + (x - 100) * size, by.y + (y - 107) * size])
        if (u < 0.5) {
            const lid = 0.5 * soft(part(u, 0.02, 0.12))
            cord(to, 0); moustache(to); eyes(to, { lids: [lid, lid] })
            if (u > 0.04) hide()
            hat(to, 0, by)
        } else {
            const under = { lids: [shut, shut], down: 46 * (1 - within(up)), owl: 1 }
            if (up > 0.02) {
                cord(to, 1); eyes(to, Object.assign({ left: 1, right: 1 }, under))
                if (v <= 0) { moustache(to, under); beak(to, under); hide() }
            }
            hat(to, v, Object.assign({ room: 5 }, by))
            if (v > 0) { moustache(to, under); beak(to, under) }
        }
        return { pieces: to, think: 0.8 * Math.sin(part(u, 0.26, 0.58) * Math.PI), thinkAt: u * 3 * 0.55 }
    }
}
/// How it stands on the way: the drawing, how much the points smear to the side, and the light that runs round in them
function change(way, u) { return Object.assign({ smear: 0, think: 0, thinkAt: 0 }, CHANGES[way](u)) }

// ---------------------------------------------------------------- gold dust

/// Off the tips of the brim as it snaps up: where, how large, how strong
const tips = (from, i, u) => {
    const v = (u - from - chance(i) * 0.05) / (0.2 + chance(i + 7) * 0.2)
    if (v < 0 || v > 1) return null
    const w = -1.35 + (chance(i + 3) - 0.5) * 1.5, d = out(v) * (16 + chance(i + 1) * 40)
    return [100 + (i % 2 ? 1 : -1) * (82 + Math.cos(w) * d * 0.6), 34 - chance(i + 2) * 22 + Math.sin(w) * d * 0.55 + v * v * 22, 0.5 + chance(i + 5) * 1.8 * (1 - v), Math.pow(1 - v, 1.3)]
}
/// From under the hat as it lands
const puff = (i, u) => {
    const v = (u - 0.24) / (0.2 + chance(i + 7) * 0.14)
    if (v < 0 || v > 1) return null
    return [100 + (i % 2 ? 1 : -1) * (60 + out(v) * (34 + chance(i) * 40)), 194 - Math.sin(v * 2.6) * (6 + chance(i + 3) * 16) + v * 9, 0.5 + chance(i + 5) * 1.7 * (1 - v), Math.pow(1 - v, 1.4)]
}
/// Off the cheek as the head turns away
const cheek = (i, u) => {
    const v = (u - 0.22 - chance(i) * 0.24) / (0.22 + chance(i + 9) * 0.18)
    if (v < 0 || v > 1) return null
    const l = out(v)
    return [172 - chance(i + 2) * 30 + l * (30 + chance(i + 4) * 34), 100 + chance(i + 6) * 80 + l * (chance(i + 8) - 0.5) * 34 + v * v * 14, 0.5 + chance(i + 5) * 1.6 * (1 - v), Math.pow(1 - v, 1.3)]
}
const DUST = {
    swing: { count: 54, at: (i, u) => tips(0.4, i, u) },
    turn: { count: 90, at: (i, u) => i > 44 ? tips(0.6, i, u) : cheek(i, u) },
    trick: { count: 80, at: (i, u) => i < 40 ? puff(i, u) : tips(0.72, i, u) }
}
/// A grain as it is drawn: the middle, how long and how thick, turned, in ink or accent, how strong
function grain(x, y, long, thick, angle, ink, light) { return { x: x, y: y, long: long, thick: thick, angle: angle, ink: ink, light: light } }
function dust(way, u) {
    const some = []
    for (let i = 0; i < DUST[way].count; i++) { const g = DUST[way].at(i, u); if (g) some.push(grain(g[0], g[1], 2 * g[2], 2 * g[2], 0, false, within(g[3]))) }
    return some
}

// ---------------------------------------------------------------- he appears

/// How long it takes; at SITS every grain sits and he is drawn as he stands, then the glass flashes and he blinks
const APPEARS = 3.2, SITS = 2.35
function arriving(t) { const g = part(t, 2.4, 2.95); return pose({ glint: g < 1 ? g : 0, lid: Math.sin(part(t, 2.95, 3.15) * Math.PI) }) }
/// How far the left side has melted together at a place, from the glass outwards. The shader does the same
function melted(x, y, t) { const from = 1.15 + Math.hypot(x - GLASS.x, y - GLASS.y) / 170 * 0.62 + (100 - x) / 100 * 0.12; return soft((t - from) / 0.35) }
/// Out of the dark the dust circles the glass and sits down, every grain on its place in the net, a trail behind it
/// while it flies
function flight(t, points, pitch) {
    const some = []
    for (const g of flown(points, pitch)) {
        const v = (t - g.begins) / 0.95
        if (v <= 0) continue
        const melts = g.x < 100 ? 1 - soft(part(melted(g.x, g.y, t), 0.5, 1)) : 1
        if (melts === 0) continue
        const sits = v > 0.8, at = v < 1 ? place(g, v) : g, X = at.x, Y = at.y, swells = part(t, g.begins + 0.76, g.begins + 1.12)
        const r = melts * g.size * Math.min(1, v * 3.2) * (sits ? 1 + 0.32 * Math.sin(swells * Math.PI) : 0.72) * within((Math.min(X, Y, 200 - X, 200 - Y) + RIM - 7) / 30)
        if (r < 0.1) continue
        if (sits) { some.push(grain(X, Y, 2 * r, 2 * r, 0, !g.accent, 1)); continue }
        const was = place(g, v - 0.03), thick = Math.max(1, Math.round(r * 2.4)) / 1.2
        some.push(grain((X + was.x) / 2, (Y + was.y) / 2, Math.hypot(X - was.x, Y - was.y) + thick, thick, Math.atan2(Y - was.y, X - was.x), false, 0.9))
    }
    return some
}
const flights = {}
/// What stays the same for every grain: its place in the net, as seen from the glass, when it begins and how it flies
function flown(points, pitch) {
    if (flights[pitch]) return flights[pitch]
    return flights[pitch] = points.map(([column, row, size, accent], i) => {
        const x = NET.x + (column + 0.5) * pitch, y = NET.y + (row + 0.5) * pitch, z = chance(i + 1), far = Math.hypot(x - GLASS.x, y - GLASS.y)
        return { x: x, y: y, size: size, accent: accent, far: far, from: Math.atan2(y - GLASS.y, x - GLASS.x), begins: far / 170 * 0.62 + z * 0.3, turns: 1.9 + chance(i + 1.37) * 1.5, wide: 14 + z * 34 }
    })
}
function place(g, v) {
    const left = Math.pow(1 - within(v), 3.4), a = g.from - left * g.turns, r = g.far * (1 + left * 0.1) + left * g.wide
    return { x: GLASS.x + r * Math.cos(a), y: GLASS.y + r * Math.sin(a) * (1 - 0.22 * left) }
}

// ---------------------------------------------------------------- his voice

/// How loud he was, 50 times a second, the last 0.64 s of it
const KEPT = 32
function silence() { return { slots: new Array(KEPT).fill(0), last: -1 } }
/// It is t, and he is this loud
function hear(heard, t, loudness) {
    const now = Math.floor(t * 50 + 0.000001)
    for (let i = Math.max(heard.last + 1, now - KEPT + 1); i <= now; i++) heard.slots[i % KEPT] = within(loudness)
    heard.last = now
}
/// How loud he was `ago` seconds before t, a little smoothed
function loud(heard, t, ago) {
    const at = a => { const i = Math.floor((t - a) * 50 + 0.000001); return i < 0 || i > heard.last || i <= heard.last - KEPT ? 0 : heard.slots[i % KEPT] }
    return (2 * at(ago) + 2 * at(ago + 0.02) + at(ago + 0.04) + at(ago + 0.06)) / 6
}
/// No word leaves the head
function hush() { const none = new Array(16).fill(0); return [Qt.matrix4x4(...none), Qt.matrix4x4(...none), Qt.matrix4x4(...none)] }
const ends = {}
/// The last point of every row on the right, by which its word leaves the head
function edge(points) {
    if (ends[points.length]) return ends[points.length]
    const last = {}
    for (const [column, row] of points) if (column >= 0 && !(last[row] >= column)) last[row] = column
    return ends[points.length] = last
}
/// For every row of the net how far the word is carried over the edge of the head, as three matrices for the shader:
/// the whole part is the column it begins behind, plus one, the rest how many points, in sixteenths. 0 is a row
/// without points
function rays(heard, t, talk, points, pitch, firstRow) {
    const last = edge(points), row = new Array(CELLS.rows).fill(0)
    for (let r = 0; r < CELLS.rows; r++) {
        const j = firstRow + r
        if (!(j in last)) continue
        const count = 9 * talk * loud(heard, t, Math.abs(NET.y + (j + 0.5) * pitch - GLASS.y) / 130 * 0.4) * (0.45 + 0.75 * chance(j + 3))
        row[r] = last[j] + 1 + count / 16
    }
    // A column of the matrix is four rows of the net
    return [0, 16, 32].map(from => Qt.matrix4x4(...Array.from({ length: 16 }, (_, i) => row[from + (i % 4) * 4 + Math.floor(i / 4)])))
}

/// The net for a size: how far one point is from the next, its first row, and the points of the butler who stands
function net(coarse) {
    const pitch = NET.pitch * (coarse ? 1.5 : 1)
    return { pitch: pitch, firstRow: Math.ceil((-RIM - NET.y) / pitch - 0.5), points: coarse ? Drawn.FORM.points.coarse : Drawn.FORM.points.fine }
}
