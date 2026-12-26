// Folders and files. Folders open where they stand; the light glides to the chosen file.
//   FileTree { paths: ["README.md", "src/main.rs", "src/net/dns.rs"]; current: "src/main.rs"; onActivated: path => show(path) }
// Up and Down walk, Right opens a folder or goes into it, Left closes it or goes out of it, Return takes, and a letter
// goes to the next name that begins with it. The folders of the chosen file are open from the start.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T

T.Control {
    id: root

    /// The files, each with its folders before it
    property var paths: []
    /// The chosen file. Bound, it follows what the window says; a press only asks (activated)
    property string current: ""
    /// The folders that are open: { "src": true }
    property var opened: ({})
    signal activated(string path)

    /// The walk by keys: a ring stands around its row
    property bool keyed: false
    readonly property bool ring: activeFocus && (keyed || visualFocus)

    /// What lies in a folder: its folders first, each by name. `depth` is that of the folder's rows
    function inside(folder, depth) {
        const pre = folder === "" ? "" : folder + "/", dirs = new Set(), files = []
        for (const p of root.paths) {
            if (!p.startsWith(pre)) continue
            const rest = p.slice(pre.length), cut = rest.indexOf("/")
            if (cut > 0) dirs.add(rest.slice(0, cut))
            else files.push(rest)
        }
        const out = []
        for (const d of [...dirs].sort()) {
            const open = !!root.opened[pre + d]
            out.push({ path: pre + d, name: d, depth: depth, folder: true, open: open })
            if (open) out.push(...root.inside(pre + d, depth + 1))
        }
        for (const f of files.sort()) out.push({ path: pre + f, name: f, depth: depth, folder: false, open: false })
        return out
    }
    function build() {
        const was = rows.count > 0 && list.currentIndex >= 0 ? rows.get(list.currentIndex).path : root.current
        root.reach()
        rows.clear()
        for (const r of root.inside("", 0)) rows.append(r)
        list.currentIndex = Math.max(0, root.rowOf(was))
        root.seek()
    }
    /// Opens the folders on the way to the chosen file
    function reach() {
        const parts = root.current.split("/").slice(0, -1)
        parts.forEach((_, i) => root.opened[parts.slice(0, i + 1).join("/")] = true)
    }
    function rowOf(path) {
        for (let i = 0; i < rows.count; i++) if (rows.get(i).path === path) return i
        return -1
    }
    function seek() { seat.row = root.rowOf(root.current) }

    function toggle(i) {
        const r = rows.get(i), path = r.path, depth = r.depth
        root.opened[path] = !r.open
        if (r.open) {
            rows.setProperty(i, "open", false)
            let n = 0
            while (i + 1 + n < rows.count && rows.get(i + 1 + n).depth > depth) n++
            if (list.currentIndex > i) list.currentIndex = Math.max(i, list.currentIndex - n)
            if (n > 0) rows.remove(i + 1, n)
        } else {
            rows.setProperty(i, "open", true)
            root.inside(path, depth + 1).forEach((x, n) => rows.insert(i + 1 + n, x))
        }
        root.seek()
    }
    function take(i) {
        if (i < 0 || i >= rows.count) return
        if (rows.get(i).folder) root.toggle(i)
        else root.activated(rows.get(i).path)
    }

    onPathsChanged: Qt.callLater(root.build)
    onCurrentChanged: {
        if (rows.count === 0) return
        if (root.rowOf(root.current) < 0 && root.current !== "") root.build()
        else root.seek()
    }
    Component.onCompleted: root.build()

    implicitWidth: 236
    implicitHeight: list.contentHeight
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Tree

    Keys.onPressed: event => {
        const i = list.currentIndex, r = i >= 0 ? rows.get(i) : null
        if (!r || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) return
        const page = Math.max(1, Math.floor(list.height / Theme.control) - 1)
        const go = to => list.currentIndex = Math.max(0, Math.min(rows.count - 1, to))
        event.accepted = true
        switch (event.key) {
        case Qt.Key_Down: go(i + 1); break
        case Qt.Key_Up: go(i - 1); break
        case Qt.Key_PageDown: go(i + page); break
        case Qt.Key_PageUp: go(i - page); break
        case Qt.Key_Home: go(0); break
        case Qt.Key_End: go(rows.count - 1); break
        case Qt.Key_Right:
            if (r.folder && !r.open) root.toggle(i)
            else if (r.folder) go(i + 1)
            break
        case Qt.Key_Left:
            if (r.folder && r.open) root.toggle(i)
            else for (let k = i - 1; k >= 0; k--) if (rows.get(k).depth < r.depth) { go(k); break }
            break
        case Qt.Key_Return: case Qt.Key_Enter: case Qt.Key_Space: root.take(i); break
        default: {
            const c = event.text.toLowerCase()
            if (c.length !== 1 || c <= " ") { event.accepted = false; return }
            for (let n = 1; n <= rows.count; n++) { const k = (i + n) % rows.count; if (rows.get(k).name.toLowerCase().startsWith(c)) { go(k); break } }
        }
        }
        root.keyed = true
    }

    ListModel { id: rows }

    contentItem: ListView {
        id: list
        // The ring of a row stands a little outside it
        leftMargin: Theme.space2
        rightMargin: Theme.space2
        topMargin: Theme.space2
        bottomMargin: Theme.space2
        clip: true
        model: rows
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Theme.durBase
        highlightMoveVelocity: -1
        T.ScrollBar.vertical: ScrollBar { }

        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Theme.durFast } }
        displaced: Transition {
            NumberAnimation { property: "y"; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { property: "opacity"; to: 1; duration: Theme.durFast }
        }

        // Where the chosen file is, also while its row is out of sight
        Item {
            id: seat
            property int row: -1
            parent: list.contentItem
            y: Math.max(0, row) * Theme.control
            width: list.width - list.leftMargin - list.rightMargin
            height: Theme.control
            Glide {
                parent: list.contentItem
                z: 0
                target: seat
                opacity: seat.row >= 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
            }
        }

        delegate: Item {
            id: row
            required property string path
            required property string name
            required property int depth
            required property bool folder
            required property bool open
            required property int index
            readonly property bool chosen: path === root.current
            readonly property bool plain: folder || chosen || over.hovered
            width: ListView.view.width - 2 * Theme.space2
            height: Theme.control
            z: ring.visible ? 2 : 1

            Accessible.role: Accessible.TreeItem
            Accessible.name: name
            Accessible.expanded: open
            Accessible.selected: chosen
            Accessible.onPressAction: root.take(row.index)

            HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                onTapped: {
                    root.keyed = false
                    root.forceActiveFocus(Qt.MouseFocusReason)
                    list.currentIndex = row.index
                    root.take(row.index)
                }
            }
            Rectangle {
                id: plate
                /// For the ring: the row has the keyboard, as a control has it
                readonly property bool visualFocus: root.ring && row.ListView.isCurrentItem
                anchors.fill: parent
                radius: Theme.radiusMd
                color: over.hovered && !row.chosen ? Theme.rowOver : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                Echo { radius: parent.radius }
                FocusRing { id: ring; target: plate }
            }
            Row {
                x: Theme.space2 + row.depth * Theme.mark
                height: parent.height
                spacing: Theme.space2
                Icon {
                    visible: row.folder
                    name: "chevron-right"
                    size: 14
                    color: Theme.textMuted
                    rotation: row.open ? 90 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on rotation { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                }
                Icon { name: row.folder ? "folder" : "file"; tinted: false; color: row.plain ? Theme.text : Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
                Label {
                    width: Math.min(implicitWidth, row.width - parent.x - x - Theme.space2)
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.name
                    color: row.plain ? Theme.text : Theme.textMuted
                    elide: Text.ElideRight
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                }
            }
        }
    }
}
