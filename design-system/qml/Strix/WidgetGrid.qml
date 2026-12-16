// The grid the widgets of the desktop stand on. It divides the room it is given into cells of
// grid-cell with a gap of space-2, and a widget covers whole cells: col, row, w, h. Widgets stand
// anywhere on it and never on one another.
// `layout` is plain data, so the shell keeps it in a file, and the person or the assistant writes it:
//   [{ id: "today", type: "agenda", col: 0, row: 0, w: 4, h: 3, props: { days: 2 } }]
// `types` names what can stand on the grid: the cells it takes when it is put on (w, h), how small
// and how large it may be pulled (minW, minH, maxW, maxH; 2 by 1 and the whole grid when not said),
// and the Widget as `component`, or as `source`, a QML file, for widgets made outside the shell; an
// entry of the layout may bring a `source` of its own:
//   { agenda: { name: "Today", w: 4, h: 3, minW: 2, minH: 2, component: agenda }, notes: { name: "Note", w: 4, h: 2, source: "Notes.qml" } }
// Every widget is moved and sized at any time. Its edges and corners answer the pointer: the cursor
// turns and the edge lights in the accent, and a pull sizes the widget as it follows the pointer.
// While it is pulled the widget lays itself out for the cells it would cover (Widget.shape), and it
// lets go onto whole cells. A drag where nothing in a widget takes the press moves it. Meanwhile the
// corners of the cells show, and the cells it would land on, in the accent when they are free.
// arranging: the body of every widget is still, so a drag anywhere moves it, the cross takes it off,
// and the shelf at the bottom lists the types that are not on the grid; a press puts one into the
// first room that is free. Every change is told with changed(layout), and the owner keeps it
// (layout = what was told); the grid writes no file itself.
// The grid stands in the same window as the wallpaper, where the compositor blurs nothing behind
// the glass. Given `backdrop`, the picture, and `backdropArea`, the item it fills, each widget
// stands on the part of the picture under it, blurred: frosted glass, so the grain and the lines
// of the print do not show through the widget.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property var layout: []
    property var types: ({})
    property bool arranging: false
    /// The picture behind the grid and the item it fills, for the frosted glass of the widgets
    property url backdrop
    property Item backdropArea: null
    signal changed(var layout)
    /// Done was pressed on the shelf: the owner ends the arranging
    signal done()

    readonly property int step: Theme.gridCell + Theme.space2
    readonly property int columns: Math.max(1, Math.floor((width + Theme.space2) / step))
    readonly property int rows: Math.max(1, Math.floor((height + Theme.space2) / step))
    /// The types that are not on the grid, as { type, name }
    readonly property var shelved: {
        const on = {}
        for (let i = 0; i < cells.count; i++) on[cells.get(i).type] = true
        return Object.keys(types).filter(t => !on[t]).map(t => ({ type: t, name: types[t].name || t }))
    }
    /// Widgets being moved or pulled right now
    property int holding: 0

    // What the entries hold beside their place: the grid's own model keeps only plain values
    property var extras: ({})
    // What the grid last told: the owner handing the same layout back changes nothing
    property string told: ""

    onLayoutChanged: if (JSON.stringify(layout || []) !== told) load()
    Component.onCompleted: load()

    function load() {
        cells.clear()
        const ex = {}
        for (const e of layout || []) {
            const t = types[e.type] || {}
            ex[e.id] = { props: e.props || {}, source: e.source || "" }
            cells.append({ wid: e.id, type: e.type, col: e.col || 0, row: e.row || 0, w: e.w || t.w || 4, h: e.h || t.h || 2 })
        }
        extras = ex
    }
    function tell() {
        const out = []
        for (let i = 0; i < cells.count; i++) {
            const c = cells.get(i), ex = extras[c.wid] || {}
            const e = { id: c.wid, type: c.type, col: c.col, row: c.row, w: c.w, h: c.h }
            if (ex.source) e.source = ex.source
            if (ex.props && Object.keys(ex.props).length) e.props = ex.props
            out.push(e)
        }
        told = JSON.stringify(out)
        changed(out)
    }
    function indexOf(id) {
        for (let i = 0; i < cells.count; i++) if (cells.get(i).wid === id) return i
        return -1
    }
    /// The cells col, row, w, h lie on the grid and hold no widget but `except`
    function free(col, row, w, h, except) {
        if (col < 0 || row < 0 || col + w > columns || row + h > rows) return false
        for (let i = 0; i < cells.count; i++) {
            const c = cells.get(i)
            if (c.wid !== except && col < c.col + c.w && c.col < col + w && row < c.row + c.h && c.row < row + h) return false
        }
        return true
    }
    /// Puts a widget of `type` into the first free room, column by column. False when there is none.
    function place(type) {
        const t = types[type]
        if (!t) return false
        const w = t.w || 4, h = t.h || 2
        for (let col = 0; col + w <= columns; col++) for (let row = 0; row + h <= rows; row++) {
            if (!free(col, row, w, h, "")) continue
            let id = type, n = 2
            while (indexOf(id) >= 0) id = type + "-" + n++
            cells.append({ wid: id, type: type, col: col, row: row, w: w, h: h })
            tell()
            return true
        }
        return false
    }
    function take(id) {
        const i = indexOf(id)
        if (i < 0) return
        cells.remove(i)
        tell()
    }
    /// Moves or sizes a widget when its new cells are free. False when they are not.
    function put(id, col, row, w, h) {
        const i = indexOf(id)
        if (i < 0 || w < 1 || h < 1 || !free(col, row, w, h, id)) return false
        const c = cells.get(i)
        if (c.col === col && c.row === row && c.w === w && c.h === h) return true
        cells.set(i, { col: col, row: row, w: w, h: h })
        tell()
        return true
    }

    ListModel { id: cells }

    // The corners of the cells, while the grid is arranged or a widget is moved or pulled
    Item {
        id: dots
        anchors.fill: parent
        opacity: root.arranging || root.holding > 0 ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
        Repeater {
            model: dots.visible ? (root.columns + 1) * (root.rows + 1) : 0
            Rectangle {
                required property int index
                x: (index % (root.columns + 1)) * root.step - Theme.space2 / 2 - 1
                y: Math.floor(index / (root.columns + 1)) * root.step - Theme.space2 / 2 - 1
                width: 2
                height: 2
                radius: 1
                color: Theme.alpha(Theme.text, 0.28)
            }
        }
    }

    // Where a moved or pulled widget would land: its cells, in the accent when they are free
    Rectangle {
        id: ghost
        property bool fits: false
        visible: false
        radius: Theme.radiusLg
        color: Theme.alpha(fits ? Theme.accent : Theme.error, 0.08)
        border.width: Theme.lineHair
        border.color: Theme.alpha(fits ? Theme.accent : Theme.error, 0.7)
        function show(col, row, w, h, id) {
            x = col * root.step
            y = row * root.step
            width = w * root.step - Theme.space2
            height = h * root.step - Theme.space2
            fits = root.free(col, row, w, h, id)
            visible = true
        }
    }

    Repeater {
        model: cells
        Item {
            id: slot
            required property string wid
            required property string type
            required property int col
            required property int row
            required property int w
            required property int h
            readonly property var kind: root.types[type] || ({})
            readonly property var extra: root.extras[wid] || ({})
            readonly property int minW: Math.max(1, kind.minW || 2)
            readonly property int minH: Math.max(1, kind.minH || 1)
            readonly property int maxW: Math.max(minW, Math.min(root.columns, kind.maxW || root.columns))
            readonly property int maxH: Math.max(minH, Math.min(root.rows, kind.maxH || root.rows))
            property bool held: false
            onHeldChanged: root.holding += held ? 1 : -1
            /// The cells it covers, or would cover while it is pulled: what its widget lays itself out for
            property int liveW: w
            property int liveH: h
            /// Where a pull began, and the cells it would land on
            property var start: null
            property var landing: null
            /// The edge or corner that is lit: -1 left or top, 1 right or bottom, 0 neither
            property int litX: 0
            property int litY: 0
            property bool lit: false

            x: col * root.step
            y: row * root.step
            width: w * root.step - Theme.space2
            height: h * root.step - Theme.space2
            z: held ? 2 : 1
            Behavior on x { enabled: !slot.held; NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Behavior on y { enabled: !slot.held; NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Behavior on width { enabled: !slot.held; NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Behavior on height { enabled: !slot.held; NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

            function rest() {
                held = false
                ghost.visible = false
                x = Qt.binding(() => col * root.step)
                y = Qt.binding(() => row * root.step)
                width = Qt.binding(() => w * root.step - Theme.space2)
                height = Qt.binding(() => h * root.step - Theme.space2)
                liveW = Qt.binding(() => w)
                liveH = Qt.binding(() => h)
            }
            function light(ex, ey, on) {
                if (on) { litX = ex; litY = ey; lit = true }
                else if (!held && litX === ex && litY === ey) lit = false
            }
            /// Pulls the edge or corner ex, ey (as litX, litY) by dx, dy from where the pull began: the
            /// widget follows the pointer within its least and greatest size and the grid, and lays itself
            /// out for the whole cells it would cover, the edge that is pulled going to the nearest line
            /// between cells and the others staying
            function pull(ex, ey, dx, dy) {
                const gap = Theme.space2, span = n => n * root.step - gap
                const right = root.columns * root.step - gap, bottom = root.rows * root.step - gap
                let l = start.x, t = start.y, r = start.x + start.w, b = start.y + start.h
                if (ex < 0) l = Math.max(0, r - span(maxW), Math.min(r - span(minW), l + dx))
                if (ex > 0) r = Math.min(right, l + span(maxW), Math.max(l + span(minW), r + dx))
                if (ey < 0) t = Math.max(0, b - span(maxH), Math.min(b - span(minH), t + dy))
                if (ey > 0) b = Math.min(bottom, t + span(maxH), Math.max(t + span(minH), b + dy))
                x = l
                y = t
                width = r - l
                height = b - t
                const cw = Math.max(minW, Math.min(maxW, Math.round((r - l + gap) / root.step)))
                const ch = Math.max(minH, Math.min(maxH, Math.round((b - t + gap) / root.step)))
                const c = ex < 0 ? col + w - cw : col, rw = ey < 0 ? row + h - ch : row
                liveW = cw
                liveH = ch
                landing = [c, rw, cw, ch]
                ghost.show(c, rw, cw, ch, wid)
            }

            // The picture under the widget, blurred and cut to its corners (Frost). It follows the
            // widget as it is moved or pulled and the grid as it moves
            Frost {
                width: slot.width
                height: slot.height
                visible: root.backdrop.toString() !== "" && root.backdropArea !== null && loader.status === Loader.Ready
                source: root.backdrop
                area: root.backdropArea
                at: {
                    slot.x; slot.y; root.x; root.y
                    return root.backdropArea ? root.mapToItem(root.backdropArea, slot.x, slot.y) : Qt.point(0, 0)
                }
                radius: loader.item && loader.item.radius !== undefined ? loader.item.radius : Theme.radiusLg
            }

            Loader {
                id: loader
                width: parent.width
                height: parent.height
                sourceComponent: slot.extra.source || slot.kind.source ? undefined : slot.kind.component
                source: slot.extra.source || slot.kind.source || ""
                onLoaded: {
                    item.arranging = Qt.binding(() => root.arranging)
                    if ("cols" in item) item.cols = Qt.binding(() => slot.liveW)
                    if ("rows" in item) item.rows = Qt.binding(() => slot.liveH)
                    const props = slot.extra.props || {}
                    for (const k in props) if (k in item) item[k] = props[k]
                }
            }
            // A type that is not there any more leaves its place to be seen and taken off
            Surface {
                anchors.fill: parent
                visible: loader.status === Loader.Error || loader.status === Loader.Null
                Label { anchors.centerIn: parent; text: slot.type; textStyle: "caption"; color: Theme.textMuted }
            }

            // A drag where nothing in the widget takes the press moves it; a control in it keeps its press
            DragHandler {
                id: drag
                target: slot
                cursorShape: Qt.ClosedHandCursor
                grabPermissions: PointerHandler.CanTakeOverFromHandlersOfDifferentType | PointerHandler.ApprovesTakeOverByAnything
                xAxis.minimum: 0
                xAxis.maximum: root.columns * root.step - Theme.space2 - slot.width
                yAxis.minimum: 0
                yAxis.maximum: root.rows * root.step - Theme.space2 - slot.height
                onActiveChanged: {
                    if (active) { slot.held = true; return }
                    root.put(slot.wid, Math.round(slot.x / root.step), Math.round(slot.y / root.step), slot.w, slot.h)
                    slot.rest()
                }
                onTranslationChanged: if (active) ghost.show(Math.round(slot.x / root.step), Math.round(slot.y / root.step), slot.w, slot.h, slot.wid)
            }

            // The lit edge: the middle of a side as a short stroke, a corner as its curve with a little
            // of both sides, in the accent on the hair line of the plate
            Shape {
                id: rim
                anchors.fill: parent
                z: 2
                opacity: slot.lit ? 1 : 0
                visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                preferredRendererType: Shape.CurveRenderer
                readonly property real r: loader.item && loader.item.radius !== undefined ? loader.item.radius : Theme.radiusLg
                readonly property string path: {
                    const W = slot.width, H = slot.height, i = 1, k = r - i, tail = Math.min(18, W / 4, H / 4)
                    const ex = slot.litX, ey = slot.litY
                    if (ex !== 0 && ey !== 0) {
                        const cx = ex < 0 ? i : W - i, cy = ey < 0 ? i : H - i
                        const hx = cx - ex * (k + tail), vy = cy - ey * (k + tail)
                        return "M " + hx + " " + cy + " L " + (cx - ex * k) + " " + cy
                            + " A " + k + " " + k + " 0 0 " + (ex * ey > 0 ? 0 : 1) + " " + cx + " " + (cy - ey * k)
                            + " L " + cx + " " + vy
                    }
                    if (ex !== 0) {
                        const len = Math.min(64, H * 0.4), xx = ex < 0 ? i : W - i
                        return "M " + xx + " " + (H - len) / 2 + " L " + xx + " " + (H + len) / 2
                    }
                    if (ey !== 0) {
                        const len = Math.min(64, W * 0.4), yy = ey < 0 ? i : H - i
                        return "M " + (W - len) / 2 + " " + yy + " L " + (W + len) / 2 + " " + yy
                    }
                    return ""
                }
                ShapePath {
                    strokeColor: Theme.accent
                    strokeWidth: 2
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    PathSvg { path: rim.path }
                }
            }

            // The handles: a strip along each side and a square on each corner, reaching half the gap out,
            // so neighbours never share one
            Repeater {
                model: [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, -1], [-1, 1], [1, 1]]
                Item {
                    id: edge
                    required property var modelData
                    readonly property int ex: modelData[0]
                    readonly property int ey: modelData[1]
                    readonly property real out: Theme.space2 / 2
                    readonly property real inside: 6
                    readonly property real corner: Theme.radiusLg + 2
                    readonly property bool isCorner: ex !== 0 && ey !== 0
                    readonly property int cursor: isCorner ? (ex === ey ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor) : ex !== 0 ? Qt.SizeHorCursor : Qt.SizeVerCursor
                    z: isCorner ? 4 : 3
                    x: ex < 0 ? -out : ex > 0 ? slot.width - (isCorner ? corner - out : inside) : corner - out
                    y: ey < 0 ? -out : ey > 0 ? slot.height - (isCorner ? corner - out : inside) : corner - out
                    width: isCorner ? corner : ex !== 0 ? out + inside : slot.width - 2 * (corner - out)
                    height: isCorner ? corner : ey !== 0 ? out + inside : slot.height - 2 * (corner - out)

                    HoverHandler {
                        id: hover
                        cursorShape: edge.cursor
                        onHoveredChanged: slot.light(edge.ex, edge.ey, hovered)
                    }
                    DragHandler {
                        target: null
                        cursorShape: edge.cursor
                        onActiveChanged: {
                            if (active) {
                                slot.start = { x: slot.x, y: slot.y, w: slot.width, h: slot.height }
                                slot.held = true
                                slot.light(edge.ex, edge.ey, true)
                                return
                            }
                            if (slot.landing) root.put(slot.wid, slot.landing[0], slot.landing[1], slot.landing[2], slot.landing[3])
                            slot.landing = null
                            slot.rest()
                            slot.light(edge.ex, edge.ey, hover.hovered)
                        }
                        onActiveTranslationChanged: if (active) slot.pull(edge.ex, edge.ey, activeTranslation.x, activeTranslation.y)
                    }
                }
            }

            IconButton {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.space2
                z: 5
                visible: root.arranging
                iconName: "x"
                onClicked: root.take(slot.wid)
            }
        }
    }

    // The shelf: what is not on the grid, to be put on it
    Surface {
        id: shelf
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: row.implicitWidth + 2 * inset
        height: Theme.control + 2 * inset
        inset: Theme.space1
        elevation: "pop"
        z: 3
        opacity: root.arranging ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
        Row {
            id: row
            x: shelf.inset
            y: shelf.inset
            spacing: Theme.space1
            Label {
                height: Theme.control
                leftPadding: Theme.space3
                rightPadding: Theme.space3
                verticalAlignment: Text.AlignVCenter
                text: "Drag to move, pull an edge to size, the cross takes off"
                color: Theme.textMuted
            }
            Repeater {
                model: root.shelved
                Button {
                    required property var modelData
                    variant: "quiet"
                    iconName: "plus"
                    text: modelData.name
                    onClicked: root.place(modelData.type)
                }
            }
            Button { variant: "primary"; text: "Done"; onClicked: root.done() }
        }
    }
}
