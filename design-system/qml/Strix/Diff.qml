// What changed in one file: new lines stand in the light, those that went lie in the shade, and the words that differ
// between an old line and the new one in its place are marked. A press on the name folds it.
//   Diff { file: "src/net/dns.rs"; lines: ["@@ -12,4 +12,4 @@ fn ask()", "     let mut tries = 0;", "-    wait(200);", "+    wait(400);"] }
//   SideSheet { id: sheet; Diff { width: parent.width; file: f.name; lines: f.lines; view: sheet.view } }
// `lines` are those of `git diff`, from the first @@ on. A long file is a list: with `view`, the Flickable it lies in,
// it is as high as all its lines and makes only those in sight; without it, it scrolls by itself where it is given
// less height than it needs. Long lines move sideways together: with the wheel and Shift, or Left and Right.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T

Rectangle {
    id: root

    property string file
    property var lines: []
    /// How many lines came and went. Counted from `lines`; to be named where those are only the beginning
    property int added: lines.reduce((n, l) => n + (l[0] === "+" ? 1 : 0), 0)
    property int removed: lines.reduce((n, l) => n + (l[0] === "-" ? 1 : 0), 0)
    /// Lines that are left out at the end
    property int more: 0
    property bool open: true
    property Flickable view: null

    component Mono: Label { textStyle: "caption"; font.family: Theme.mono; height: root.lineHeight }

    /// The height of a line, and the width of a letter
    readonly property int lineHeight: Theme.styles.code.lineHeight
    readonly property real letter: metrics.advanceWidth
    /// Room for the line numbers, and for the sign
    readonly property real numbers: Math.max(3, String(rows.reduce((n, r) => Math.max(n, r.n), 0)).length) * letter + Theme.space3
    readonly property real gutter: numbers + 3 * letter

    /// { kind: same | add | del | cut, text, n, from, to }: n is the number of the line, of the old file for one that
    /// went; from and to are the letters that differ
    readonly property var rows: {
        const out = []
        let was = 1, now = 1
        for (let i = 0; i < root.lines.length; i++) {
            const l = root.lines[i]
            if (l[0] === "@") {
                const m = /^@@ -(\d+)\S* \+(\d+)\S* @@ ?(.*)$/.exec(l)
                if (m) { was = Number(m[1]); now = Number(m[2]) }
                // Before the first line there is nothing left out that needs a gap
                if (out.length > 0 || m?.[3]) out.push({ kind: "cut", text: m ? m[3] : "", n: 0, from: 0, to: 0 })
            } else if (l[0] === "\\") {
                // "\ No newline at end of file" is no line of the file
                continue
            } else if (l[0] === "-" || l[0] === "+") {
                const gone = [], come = []
                while (root.lines[i]?.[0] === "-") gone.push(root.lines[i++].slice(1))
                while (root.lines[i]?.[0] === "+") come.push(root.lines[i++].slice(1))
                i--
                const pairs = gone.length === come.length ? gone.map((g, k) => root.differ(g, come[k])) : []
                gone.forEach((t, k) => out.push({ kind: "del", text: t, n: was++, from: pairs[k]?.from ?? 0, to: pairs[k] ? t.length - pairs[k].tail : 0 }))
                come.forEach((t, k) => out.push({ kind: "add", text: t, n: now++, from: pairs[k]?.from ?? 0, to: pairs[k] ? t.length - pairs[k].tail : 0 }))
            } else {
                was++
                out.push({ kind: "same", text: l.slice(1), n: now++, from: 0, to: 0 })
            }
        }
        if (root.more > 0) out.push({ kind: "cut", text: root.more + (root.more === 1 ? " more line" : " more lines"), n: 0, from: 0, to: 0 })
        return out
    }
    /// What two lines have in common at both ends; null where that is next to nothing
    function differ(a, b) {
        let from = 0, tail = 0
        const least = Math.min(a.length, b.length)
        while (from < least && a[from] === b[from]) from++
        while (tail < least - from && a[a.length - 1 - tail] === b[b.length - 1 - tail]) tail++
        return from + tail < 4 ? null : { from: from, tail: tail }
    }

    /// How far the lines are moved to the left, and how far they can be
    property real side: 0
    readonly property real longest: rows.reduce((n, r) => Math.max(n, r.text.length), 0) * letter + 2 * Theme.space3
    readonly property real sideMost: Math.max(0, longest - (list.width - gutter))
    function slide(by) { side = Math.max(0, Math.min(sideMost, side + by)) }
    onSideMostChanged: slide(0)

    /// All of its lines, as high as they are
    readonly property real whole: rows.length * lineHeight + 2 * Theme.space1 + under
    /// Room under the last line for the bar that goes sideways
    readonly property real under: sideMost > 0 ? Theme.space3 : 0
    property real unfolded: open && rows.length > 0 ? 1 : 0
    Behavior on unfolded { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    implicitWidth: 640
    implicitHeight: head.height + unfolded * whole
    radius: Theme.radiusMd
    color: Theme.alpha(Theme.surfaceSunken, 0.8)

    TextMetrics { id: metrics; text: "0"; font.family: Theme.mono; font.pixelSize: Theme.styles.caption.pixelSize }
    Lit { radius: parent.radius; dust: 0; lies: 0.5; answers: false }

    T.AbstractButton {
        id: head
        width: parent.width
        height: Theme.control + Theme.space2
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.name: root.file
        Accessible.expanded: root.open
        onClicked: root.open = !root.open
        Keys.onReturnPressed: click()
        Keys.onEnterPressed: click()
        Keys.onLeftPressed: root.slide(-8 * root.letter)
        Keys.onRightPressed: root.slide(8 * root.letter)
        HoverHandler { cursorShape: Qt.PointingHandCursor }

        contentItem: Item {
            Icon {
                id: chevron
                // Nothing to unfold: a picture, a file that only moved
                visible: root.rows.length > 0
                x: Theme.space3
                anchors.verticalCenter: parent.verticalCenter
                name: "chevron-right"
                size: 14
                rotation: root.open ? 90 : 0
                Behavior on rotation { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
            Label {
                anchors { left: chevron.right; leftMargin: Theme.space2; right: strokes.left; rightMargin: Theme.space3; verticalCenter: parent.verticalCenter }
                text: root.file
                textStyle: "caption"
                font.family: Theme.mono
                font.weight: Font.Medium
                // The name of a file says more at its end
                elide: Text.ElideLeft
            }
            Ruler {
                id: strokes
                readonly property real share: root.added / Math.max(1, root.added + root.removed)
                anchors { right: count.left; rightMargin: Theme.space2; verticalCenter: parent.verticalCenter }
                width: 60
                height: Theme.space3
                still: 1
                pitch: 5
                high: share > 0 ? share : -0.1
            }
            Label { id: count; anchors { right: parent.right; rightMargin: Theme.space3; verticalCenter: parent.verticalCenter } text: root.added + root.removed; textStyle: "caption"; color: Theme.textMuted }
        }
        background: Rectangle {
            radius: Theme.radiusMd
            color: head.hovered ? Theme.rowOver : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
            FocusRing { target: head }
        }
    }
    Rectangle { y: head.height; width: parent.width; height: Theme.lineHair; color: Theme.border; opacity: root.unfolded }

    Item {
        id: body
        y: head.height
        // As far in as the corners are round
        x: Theme.space1
        width: root.width - 2 * Theme.space1
        height: Math.max(0, root.height - head.height)
        clip: true
        visible: height > 0

        // In a longer page: the part of it that is in sight
        property real above: 0
        property real below: height
        function look() {
            if (!root.view) return
            const y = body.mapToItem(root.view.contentItem, 0, 0).y - root.view.contentY
            body.above = Math.max(0, Math.min(body.height, -y))
            body.below = Math.max(body.above, Math.min(body.height, root.view.height - y))
        }
        onHeightChanged: look()
        Component.onCompleted: Qt.callLater(look)
        Connections {
            target: root.view
            function onContentYChanged() { body.look() }
            function onHeightChanged() { body.look() }
            function onContentHeightChanged() { Qt.callLater(body.look) }
        }
        Connections { target: root; function onYChanged() { Qt.callLater(body.look) } }

        ListView {
            id: list
            readonly property real at: root.view ? body.above : 0
            onAtChanged: contentY = at - topMargin
            y: at
            width: parent.width
            height: root.view ? body.below - body.above : parent.height
            topMargin: Theme.space1
            bottomMargin: Theme.space1 + root.under
            interactive: !root.view && contentHeight + topMargin + bottomMargin > height + 1
            boundsBehavior: Flickable.StopAtBounds
            reuseItems: true
            model: root.unfolded > 0 ? root.rows : []
            T.ScrollBar.vertical: ScrollBar { visible: list.interactive }

            delegate: Item {
                id: line
                required property var modelData
                readonly property string kind: modelData.kind
                width: ListView.view.width
                height: root.lineHeight

                // look: gradient because the light falls in from the side where the sign stands
                Rectangle {
                    visible: line.kind === "add"
                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Theme.alpha(Theme.accentText, 0.18) }
                        GradientStop { position: 1; color: Theme.alpha(Theme.accentText, 0.07) }
                    }
                    Rectangle { width: Theme.lineBold; height: parent.height; color: Theme.accentText }
                }
                Rectangle { visible: line.kind === "del" || line.kind === "cut"; anchors.fill: parent; color: line.kind === "del" ? Theme.surfaceSunken : Theme.rowOver }

                Mono { visible: line.modelData.n > 0; width: root.numbers; horizontalAlignment: Text.AlignRight; text: line.modelData.n; color: Theme.textFaint; opacity: line.kind === "del" ? 0.6 : 1 }
                Mono { visible: line.kind === "add" || line.kind === "del"; x: root.numbers + root.letter; text: line.kind === "add" ? "+" : "−"; color: line.kind === "add" ? Theme.accentText : Theme.textFaint }
                Item {
                    x: root.gutter
                    width: parent.width - x
                    height: parent.height
                    clip: root.sideMost > 0
                    Rectangle {
                        visible: line.modelData.to > line.modelData.from
                        x: line.modelData.from * root.letter - root.side
                        width: (line.modelData.to - line.modelData.from) * root.letter
                        height: parent.height
                        radius: Theme.space1 - 1
                        color: line.kind === "add" ? Theme.alpha(Theme.accentText, 0.28) : Theme.alpha(Theme.text, 0.13)
                    }
                    Mono {
                        x: -root.side
                        text: line.modelData.text
                        color: line.kind === "add" ? Theme.text : line.kind === "same" ? Theme.alpha(Theme.text, 0.82) : Theme.textFaint
                    }
                }
            }
        }

        // Sideways, under the last line; where that is not in sight, the wheel with Shift and the arrow keys do it
        ScrollBar {
            orientation: Qt.Horizontal
            visible: root.sideMost > 0 && body.below > body.height - root.under
            x: root.gutter
            y: list.y + list.height - height
            width: list.width - x - Theme.space2
            size: (list.width - root.gutter) / root.longest
            position: root.side / root.longest
            onPositionChanged: if (pressed) root.side = Math.min(root.sideMost, position * root.longest)
        }
        WheelHandler {
            enabled: root.sideMost > 0
            orientation: Qt.Horizontal
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            target: null
            onWheel: event => root.slide(event.pixelDelta.x !== 0 ? -event.pixelDelta.x : -event.angleDelta.x / 120 * 6 * root.letter)
        }
        WheelHandler {
            enabled: root.sideMost > 0
            acceptedModifiers: Qt.ShiftModifier
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            target: null
            onWheel: event => root.slide(-event.angleDelta.y / 120 * 6 * root.letter)
        }
    }
}
