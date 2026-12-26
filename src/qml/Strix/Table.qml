// Records with columns: hair lines between rows, never stripes; numbers right-aligned in mono.
//   Table {
//       columns: [{ title: "Instance", role: "id", mono: true, width: 120 }, { title: "Role", role: "role", fill: true },
//                 { title: "Memory", role: "mem", numeric: true, sort: "memGiB" }]
//       model: instances; onActivated: (row) => open(row)
//   }
// A column with `tone` names another role: "error", "warning" or "success" there colours the word of
// this row, so a machine that is down is found at a glance. The word itself has to say it as well.
// A header sorts by its column. Up and Down move between rows, Enter or a double click opens one.
pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    /// One entry per column: title, role, width (fixed px) or fill, numeric, mono, tone (the role with the tone), sort (another role to sort by), sortable
    property var columns: []
    /// The records: objects with the roles of the columns
    property var model: []
    /// The height of a row
    property int rowHeight: Theme.control + 4
    property string sortRole: ""
    property bool descending: false
    /// Index into the rows as shown; -1 for none
    property alias currentIndex: list.currentIndex
    readonly property var current: currentIndex >= 0 ? rows[currentIndex] : null
    signal activated(var row)

    readonly property var rows: {
        const out = root.model.slice()
        if (root.sortRole === "") return out
        const col = root.columns.find(c => (c.sort || c.role) === root.sortRole)
        const numeric = !!(col && col.numeric)
        out.sort((a, b) => {
            const x = a[root.sortRole], y = b[root.sortRole]
            const c = numeric ? Number(x) - Number(y) : String(x).localeCompare(String(y), undefined, { numeric: true })
            return root.descending ? -c : c
        })
        return out
    }
    readonly property var widths: {
        let fixed = 0, fills = 0
        for (const c of root.columns) { if (c.fill) fills++; else fixed += c.width || 120 }
        const rest = Math.max(0, root.width - fixed)
        return root.columns.map(c => c.fill ? rest / Math.max(1, fills) : (c.width || 120))
    }
    function sortBy(c) {
        const r = c.sort || c.role
        if (root.sortRole === r) root.descending = !root.descending
        else { root.sortRole = r; root.descending = false }
    }

    implicitWidth: 640
    implicitHeight: head.height + Math.min(list.contentHeight, 12 * Theme.control)

    Item {
        id: head
        width: parent.width
        height: Theme.control
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: Theme.lineHair; color: Theme.borderStrong }
        Row {
            anchors.fill: parent
            Repeater {
                model: root.columns
                Item {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool sorted: (modelData.sort || modelData.role) === root.sortRole
                    readonly property bool sortable: modelData.sortable !== false
                    width: root.widths[index]
                    height: parent.height
                    HoverHandler { id: over; enabled: cell.sortable; cursorShape: Qt.PointingHandCursor }
                    TapHandler { enabled: cell.sortable; onTapped: root.sortBy(cell.modelData) }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        x: cell.modelData.numeric ? parent.width - width - Theme.space3 : Theme.space3
                        spacing: Theme.space1
                        layoutDirection: cell.modelData.numeric ? Qt.RightToLeft : Qt.LeftToRight
                        Label {
                            text: cell.modelData.title
                            textStyle: "caption"
                            font.weight: Font.Medium
                            color: cell.sorted || over.hovered ? Theme.text : Theme.textMuted
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Icon {
                            name: "chevron-up"
                            size: 12
                            color: Theme.text
                            opacity: cell.sorted ? 1 : over.hovered ? 0.5 : 0
                            rotation: cell.sorted && root.descending ? 180 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                            Behavior on rotation { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                        }
                    }
                }
            }
        }
    }

    ListView {
        id: list
        anchors { top: head.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        model: root.rows
        currentIndex: -1
        keyNavigationEnabled: true
        boundsBehavior: Flickable.StopAtBounds
        Keys.onReturnPressed: if (currentIndex >= 0) root.activated(root.rows[currentIndex])
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool chosen: ListView.isCurrentItem
            width: ListView.view.width
            height: root.rowHeight
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                onTapped: { list.currentIndex = row.index; list.forceActiveFocus() }
                onDoubleTapped: root.activated(row.modelData)
            }
            Rectangle {
                anchors.fill: parent
                radius: Theme.radiusMd
                color: row.chosen ? Theme.chosen : hover.hovered ? Theme.rowOver : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                Echo { }
            }
            Lit { visible: row.chosen; radius: Theme.radiusMd; lies: 2.4; dust: 1.4; answers: false }
            Row {
                anchors.fill: parent
                Repeater {
                    model: root.columns
                    Label {
                        required property var modelData
                        required property int index
                        width: root.widths[index]
                        height: row.height
                        leftPadding: Theme.space3
                        rightPadding: Theme.space3
                        text: row.modelData[modelData.role] ?? ""
                        textStyle: modelData.numeric || modelData.mono ? "code" : "body"
                        readonly property string tone: modelData.tone ? row.modelData[modelData.tone] ?? "" : ""
                        color: tone === "error" ? Theme.error : tone === "warning" ? Theme.warning : tone === "success" ? Theme.success : modelData.numeric ? Theme.textMuted : Theme.text
                        horizontalAlignment: modelData.numeric ? Text.AlignRight : Text.AlignLeft
                        elide: Text.ElideRight
                        // How much of the whole it is, as strokes beside the figure
                        Ruler {
                            readonly property real part: modelData.share ? Math.min(100, row.modelData[modelData.share] || 0) : 0
                            visible: !!modelData.share && parent.text !== ""
                            x: Theme.space5
                            width: parent.width - x - Theme.space3 - Theme.space7
                            height: Theme.space3
                            anchors.verticalCenter: parent.verticalCenter
                            still: 1
                            pitch: 5
                            high: part / 100
                            ink: part >= 85 ? Theme.accentText : Theme.alpha(Theme.text, 0.82)
                        }
                    }
                }
            }
            Rectangle { visible: row.index < list.count - 1; anchors.bottom: parent.bottom; width: parent.width; height: Theme.lineHair; color: Theme.border }
        }
    }
}
