// The commits of a branch, day by day on one line, the newest on top. Each is a moon: the newest is full, and one
// fills under the pointer. A branch bends away from the line where it was merged and comes back where it began.
//   CommitLine {
//       model: [{ id: "4f1c2aa", title: "Raise the timeout", note: "fix, net", who: "Ada", day: "Today", time: "18:37", when: "1 h ago",
//                 files: 1, added: 6, removed: 2, lane: 0, merge: false }]
//       onActivated: index => open(index)
//   }
// `merge` is a commit that brings a branch back, `lane` 1 a commit on that branch. A `day` stands over the first commit
// that names it; leave it out for a day that needs no name. Resting on the number of a commit tells more about it.
// Up and Down walk, Return opens. The rows stand space-2 in from both sides, room for the ring of the keyboard.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T

T.Control {
    id: root

    property var model: []
    /// The commit that is open somewhere, in a SideSheet: its row lies in the light; -1 for none
    property int chosen: -1
    signal activated(int index)

    /// The walk by keys: a ring stands around its row
    property bool keyed: false
    readonly property bool ring: activeFocus && (keyed || visualFocus)

    readonly property int rowHeight: Theme.control + Theme.space2
    readonly property int moon: 12
    /// Too narrow for the strokes and the number
    readonly property bool narrow: width < 620
    readonly property int lanes: Math.max(1, model.reduce((n, c) => Math.max(n, c.lane ?? 0), 0))

    /// Where a lane runs, from the left edge of a row
    function laneX(lane) { return Theme.space4 + lane * Theme.mark }

    /// One entry per row, { day } or { commit, at }, each with the lines that come into it from above (`up`) and
    /// leave it below (`down`), as pairs of lanes: [from, to]
    readonly property var rows: {
        const out = []
        let day = ""
        root.model.forEach((c, i) => {
            if (c.day && c.day !== day) out.push({ day: c.day, up: [], down: [] })
            day = c.day ?? ""
            out.push({ commit: c, at: i, lane: c.lane ?? 0, up: [], down: [] })
        })
        // What leaves row r on lane a and comes into the next one on lane b
        const link = (r, a, b) => { if (r >= 0 && r < out.length) out[r].down.push([a, b]); if (r + 1 < out.length) out[r + 1].up.push([a, b]) }
        const run = (first, last, from, lane, to) => {
            for (let r = first; r <= last; r++) link(r, r === first ? from : lane, r === last ? to : lane)
        }
        const first = out.findIndex(r => r.commit && r.lane === 0)
        if (first >= 0) run(first, out.length - 1, 0, 0, 0)
        for (let lane = 1; lane <= root.lanes; lane++) {
            // A branch: from the merge above it to the first commit beside it below its last one
            let open = null
            const close = () => { if (open) run(open.start, open.end >= 0 ? open.end - 1 : out.length - 1, open.from, lane, open.end >= 0 ? out[open.end].lane : lane) }
            let merge = -1
            out.forEach((r, i) => {
                if (!r.commit) return
                if (r.lane === lane) {
                    if (!open) open = { start: merge >= 0 ? merge : i, from: merge >= 0 ? out[merge].lane : lane, end: -1 }
                    open.end = -1
                    merge = -1
                } else if (r.lane < lane) {
                    if (open && open.end < 0) open.end = i
                    if (r.commit.merge) { close(); open = null; merge = i }
                }
            })
            close()
        }
        return out
    }
    /// The lines of a row as one path. Half of every bend lies in the row it leaves, half in the one it comes to
    function line(row) {
        const h = root.rowHeight, c = h / 2, gap = lane => row.commit && row.lane === lane ? root.moon / 2 : 0
        let d = ""
        for (const [a, b] of row.up) {
            const xa = root.laneX(a), xb = root.laneX(b), m = (xa + xb) / 2, end = c - gap(b)
            d += a === b ? `M${xb} 0V${end}` : `M${m} 0C${(m + xb) / 2} ${h / 8} ${xb} ${h / 4} ${xb} ${end}`
        }
        for (const [a, b] of row.down) {
            const xa = root.laneX(a), xb = root.laneX(b), m = (xa + xb) / 2, start = c + gap(a)
            d += a === b ? `M${xa} ${start}V${h}` : `M${xa} ${start}C${xa} ${h * 3 / 4} ${(m + xa) / 2} ${h * 7 / 8} ${m} ${h}`
        }
        return d
    }

    function walk(by) {
        const step = Math.sign(by)
        let to = list.currentIndex
        for (let left = Math.abs(by); left > 0; left--) {
            let next = to + step
            while (rows[next] && !rows[next].commit) next += step
            if (!rows[next]) break
            to = next
        }
        list.currentIndex = to
    }

    implicitWidth: 720
    implicitHeight: Math.min(12, rows.length) * rowHeight
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.List

    onRowsChanged: { card.close(); list.currentIndex = rows.findIndex(r => r.commit) }
    Keys.onPressed: event => {
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return
        const page = Math.max(1, Math.floor(list.height / root.rowHeight) - 1)
        const by = ({ [Qt.Key_Down]: 1, [Qt.Key_Up]: -1, [Qt.Key_PageDown]: page, [Qt.Key_PageUp]: -page, [Qt.Key_Home]: -rows.length, [Qt.Key_End]: rows.length })[event.key]
        if (by !== undefined) root.walk(by)
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) { if (list.currentIndex >= 0) root.activated(root.rows[list.currentIndex].at) }
        else return
        root.keyed = true
        event.accepted = true
    }

    /// More about the commit whose number the pointer rests on
    function point(item, commit) {
        if (card.parent !== item) card.close()
        card.parent = item
        card.about = commit
        card.over = true
    }
    HoverCard {
        id: card
        property var about: null
        readonly property int files: about?.files ?? 0
        function lines(n) { return n + (n === 1 ? " line" : " lines") }
        Label { width: parent.width; text: card.about?.title ?? ""; textStyle: "heading"; wrapMode: Text.WordWrap }
        Label { width: parent.width; text: [card.about?.who, card.about?.when].filter(t => t).join(", "); color: Theme.textMuted; wrapMode: Text.WordWrap }
        Label {
            width: parent.width
            text: !card.about ? "" : card.about.merge ? "Brings a branch back" : card.files + (card.files === 1 ? " file, " : " files, ") + card.lines(card.about.added ?? 0) + " added, " + (card.about.removed ?? 0) + " removed"
            color: Theme.textMuted
            wrapMode: Text.WordWrap
        }
    }

    TextMetrics { id: mono; text: "0"; font.family: Theme.mono; font.pixelSize: Theme.styles.caption.pixelSize }

    contentItem: ListView {
        id: list
        clip: true
        model: root.rows
        currentIndex: 0
        bottomMargin: Theme.space3
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Theme.durBase
        highlightMoveVelocity: -1
        T.ScrollBar.vertical: ScrollBar { }

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property var commit: modelData.commit ?? null
            readonly property bool chosen: !!commit && modelData.at === root.chosen
            width: ListView.view.width
            height: root.rowHeight
            z: ring.visible ? 1 : 0

            Accessible.role: commit ? Accessible.ListItem : Accessible.StaticText
            Accessible.name: commit ? commit.title : modelData.day
            Accessible.onPressAction: if (commit) root.activated(modelData.at)

            HoverHandler { id: over; enabled: !!row.commit; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                enabled: !!row.commit
                onTapped: {
                    root.keyed = false
                    root.forceActiveFocus(Qt.MouseFocusReason)
                    list.currentIndex = row.index
                    root.activated(row.modelData.at)
                }
            }

            Item {
                id: inner
                x: Theme.space2
                width: parent.width - 2 * Theme.space2
                height: parent.height

                Rectangle {
                    id: plate
                    /// For the ring: the row has the keyboard, as a control has it
                    readonly property bool visualFocus: root.ring && row.ListView.isCurrentItem
                    visible: !!row.commit
                    anchors.fill: parent
                    radius: Theme.radiusMd
                    color: row.chosen ? Theme.chosen : over.hovered ? Theme.rowOver : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                    Echo { radius: parent.radius }
                    Lit { visible: row.chosen; radius: parent.radius; lies: 1.7; dust: 1.4; answers: false; ink: LightFall.glow }
                    FocusRing { id: ring; target: plate }
                }

                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeColor: Theme.alpha(Theme.light, 0.4)
                        strokeWidth: Theme.lineHair
                        // The next row goes on where this one ends
                        capStyle: ShapePath.FlatCap
                        fillColor: "transparent"
                        PathSvg { path: root.line(row.modelData) }
                    }
                }
                Phase {
                    visible: !!row.commit
                    x: root.laneX(row.modelData.lane ?? 0) - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.moon
                    ring: Theme.alpha(Theme.light, 0.75)
                    full: row.modelData.at === 0 || row.chosen || over.hovered || plate.visualFocus ? 1 : 0
                    Behavior on full { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                }

                Label {
                    visible: !row.commit
                    x: words.x
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.day ?? ""
                    textStyle: "aside"
                }

                Row {
                    id: words
                    x: root.laneX(root.lanes) + Theme.space5
                    width: facts.x - x - Theme.space4
                    height: parent.height
                    visible: !!row.commit
                    spacing: Theme.space2
                    Label {
                        id: title
                        width: Math.min(implicitWidth, words.width)
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.commit?.title ?? ""
                        textStyle: "label"
                        elide: Text.ElideRight
                    }
                    Label {
                        // Whole or not at all: the title needs the room more
                        visible: text !== "" && title.implicitWidth + parent.spacing + implicitWidth <= words.width
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.commit?.note ?? ""
                        color: Theme.textMuted
                    }
                }

                Row {
                    id: facts
                    anchors { right: parent.right; rightMargin: Theme.space3 }
                    height: parent.height
                    visible: !!row.commit
                    spacing: Theme.space4
                    Row {
                        id: size
                        readonly property int added: row.commit?.added ?? 0
                        readonly property int all: added + (row.commit?.removed ?? 0)
                        visible: !root.narrow
                        width: 60 + Theme.space2 + Theme.space6
                        height: parent.height
                        spacing: Theme.space2
                        Ruler {
                            visible: !row.commit?.merge
                            anchors.verticalCenter: parent.verticalCenter
                            width: 60
                            height: Theme.space3
                            still: 1
                            pitch: 5
                            high: size.added > 0 ? size.added / size.all : -0.1
                        }
                        Label { anchors.verticalCenter: parent.verticalCenter; text: row.commit?.merge ? "Merge" : size.all; textStyle: "caption"; color: Theme.textMuted }
                    }
                    Label {
                        id: hash
                        visible: !root.narrow
                        width: 7 * mono.advanceWidth
                        // As high as its text: in the gap before the card the pointer is not on the number of the next row
                        anchors.verticalCenter: parent.verticalCenter
                        text: (row.commit?.id ?? "").slice(0, 7)
                        textStyle: "caption"
                        font.family: Theme.mono
                        color: rests.hovered ? Theme.text : Theme.textFaint
                        Behavior on color { ColorAnimation { duration: Theme.durFast } }
                        HoverHandler { id: rests; onHoveredChanged: { if (hovered) root.point(hash, row.commit); else if (card.parent === hash) card.over = false } }
                    }
                    Label {
                        width: Theme.space7
                        height: parent.height
                        horizontalAlignment: Text.AlignRight
                        text: row.commit?.time ?? ""
                        textStyle: "caption"
                        color: Theme.textMuted
                    }
                }
            }
        }
    }
}
