// The grid the widgets of the desktop stand on. It divides the room it is given into cells of
// grid-cell with a gap of space-2, and a widget covers whole cells: col, row, w, h. Widgets stand
// anywhere on it and never on one another.
// `layout` is plain data, so the shell keeps it in a file, and the person or the assistant writes it:
//   [{ id: "today", type: "agenda", col: 0, row: 0, w: 4, h: 3, folded: false, props: { days: 2 } }]
// `types` names what can stand on the grid. A type gives a Widget as `component`, or as `source`,
// a QML file, for widgets made outside the shell; an entry of the layout may bring a `source` of its own:
//   { agenda: { name: "Today", w: 4, h: 3, component: agenda }, notes: { name: "Note", w: 4, h: 2, source: "Notes.qml" } }
// arranging: the cells show, a widget is dragged to other cells and sized by the grip in its
// corner, the cross takes it off, and the shelf at the bottom lists the types that are not on the
// grid; a press puts one into the first room that is free. Every change is told with
// changed(layout), and the owner keeps it (layout = what was told); the grid writes no file itself.
// The grid stands in the same window as the wallpaper, where the compositor blurs nothing behind
// the glass. Given `backdrop`, the picture, and `backdropArea`, the item it fills, each widget
// stands on the part of the picture under it, blurred: frosted glass, so the grain and the lines
// of the print do not show through the widget.
import QtQuick
import QtQuick.Effects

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
            cells.append({ wid: e.id, type: e.type, col: e.col || 0, row: e.row || 0, w: e.w || t.w || 4, h: e.h || t.h || 2, folded: !!e.folded })
        }
        extras = ex
    }
    function tell() {
        const out = []
        for (let i = 0; i < cells.count; i++) {
            const c = cells.get(i), ex = extras[c.wid] || {}
            const e = { id: c.wid, type: c.type, col: c.col, row: c.row, w: c.w, h: c.h, folded: c.folded }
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
            cells.append({ wid: id, type: type, col: col, row: row, w: w, h: h, folded: false })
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
        cells.set(i, { col: col, row: row, w: w, h: h })
        tell()
        return true
    }

    ListModel { id: cells }

    // The corners of the cells, while the grid is arranged
    Repeater {
        model: root.arranging ? (root.columns + 1) * (root.rows + 1) : 0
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

    // Where a dragged or sized widget would land: its cells, in the accent when they are free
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
            required property bool folded
            readonly property var kind: root.types[type] || ({})
            readonly property var extra: root.extras[wid] || ({})
            property bool held: false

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
            }

            // The picture under the widget, blurred and cut to its corners: decoded small, as it
            // is only seen blurred, and shared by every widget
            readonly property point at: {
                slot.x; slot.y; root.x; root.y
                return root.backdropArea ? root.mapToItem(root.backdropArea, slot.x, slot.y) : Qt.point(0, 0)
            }
            Item {
                id: under
                width: slot.width
                height: loader.height
                visible: false
                clip: true
                layer.enabled: frost.visible
                Image {
                    x: -slot.at.x
                    y: -slot.at.y
                    width: root.backdropArea ? root.backdropArea.width : 0
                    height: root.backdropArea ? root.backdropArea.height : 0
                    source: root.backdrop
                    sourceSize: Qt.size(640, 0)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    retainWhileLoading: true
                }
            }
            Rectangle {
                id: shape
                width: under.width
                height: under.height
                radius: loader.item && loader.item.radius !== undefined ? loader.item.radius : Theme.radiusLg
                visible: false
                layer.enabled: frost.visible
            }
            MultiEffect {
                id: frost
                width: under.width
                height: under.height
                visible: root.backdrop.toString() !== "" && root.backdropArea !== null && loader.status === Loader.Ready
                source: under
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 1
                blurMax: 32
                maskEnabled: true
                maskSource: shape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }

            Loader {
                id: loader
                width: parent.width
                // A folded widget keeps its cells and shows only its head
                height: item && item.folded ? item.headHeight : parent.height
                sourceComponent: slot.extra.source || slot.kind.source ? undefined : slot.kind.component
                source: slot.extra.source || slot.kind.source || ""
                onLoaded: {
                    item.arranging = Qt.binding(() => root.arranging)
                    item.folded = slot.folded
                    const props = slot.extra.props || {}
                    for (const k in props) if (k in item) item[k] = props[k]
                }
            }
            // The fold of a widget is part of the layout
            Connections {
                target: loader.item
                ignoreUnknownSignals: true
                function onFoldedChanged() {
                    const i = root.indexOf(slot.wid)
                    if (i >= 0 && cells.get(i).folded !== loader.item.folded) { cells.setProperty(i, "folded", loader.item.folded); root.tell() }
                }
            }
            // A type that is not there any more leaves its place to be seen and taken off
            Surface {
                anchors.fill: parent
                visible: loader.status === Loader.Error || loader.status === Loader.Null
                Label { anchors.centerIn: parent; text: slot.type; textStyle: "caption"; color: Theme.textMuted }
            }

            DragHandler {
                id: drag
                enabled: root.arranging
                target: slot
                cursorShape: Qt.ClosedHandCursor
                onActiveChanged: {
                    if (active) { slot.held = true; return }
                    const c = Math.round(slot.x / root.step), r = Math.round(slot.y / root.step)
                    root.put(slot.wid, c, r, slot.w, slot.h)
                    slot.rest()
                }
                onTranslationChanged: if (active) ghost.show(Math.round(slot.x / root.step), Math.round(slot.y / root.step), slot.w, slot.h, slot.wid)
            }

            IconButton {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.space2
                visible: root.arranging
                iconName: "x"
                onClicked: root.take(slot.wid)
            }
            // The grip: three short strokes in the corner; a drag sizes the widget by whole cells
            Item {
                id: grip
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: Theme.control
                height: Theme.control
                visible: root.arranging && !(loader.item && loader.item.folded)
                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        width: 6 + 5 * index
                        height: 1.5
                        radius: 1
                        color: Theme.alpha(Theme.text, sizer.active || over.hovered ? 0.9 : 0.5)
                        rotation: -45
                        x: grip.width - Theme.space2 - width + index * 1.5 - 2
                        y: grip.height - Theme.space2 - 3 - index * 3.5
                    }
                }
                HoverHandler { id: over; cursorShape: Qt.SizeFDiagCursor }
                DragHandler {
                    id: sizer
                    target: null
                    property real w0
                    property real h0
                    function cellsWide() { return Math.max(slot.kind.minW || 2, Math.round((w0 + activeTranslation.x + Theme.space2) / root.step)) }
                    function cellsHigh() { return Math.max(slot.kind.minH || 1, Math.round((h0 + activeTranslation.y + Theme.space2) / root.step)) }
                    onActiveChanged: {
                        if (active) { w0 = slot.width; h0 = slot.height; slot.held = true; return }
                        root.put(slot.wid, slot.col, slot.row, cellsWide(), cellsHigh())
                        slot.rest()
                    }
                    onActiveTranslationChanged: if (active) {
                        slot.width = Math.max(root.step, w0 + activeTranslation.x)
                        slot.height = Math.max(Theme.gridCell, h0 + activeTranslation.y)
                        ghost.show(slot.col, slot.row, cellsWide(), cellsHigh(), slot.wid)
                    }
                }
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
                text: "Drag to move, the corner sizes, the cross takes off"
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
