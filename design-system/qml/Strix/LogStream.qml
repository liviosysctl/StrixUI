// Lines from programs as they come: the journal of a host, the console of a server, the logs of a service.
//   LogStream { id: log; title: "git-01, journal"; height: 280 }
//   log.add({ time: "11:42:07", host: "forgejo", level: "info", text: "Mirror of strix-plan updated" })
// Only warning and error carry a colour. It follows the newest line while it is at the bottom; scrolled back it holds
// still and a button brings it back. The filter marks what it finds and hides the rest.
pragma ComponentBehavior: Bound

import QtQuick

Rectangle {
    id: root

    property string title
    /// The lines: a ListModel with the roles time, host, level, text
    property ListModel lines: ListModel { }
    readonly property alias filter: search.text
    function add(line) { lines.append(line) }

    readonly property bool atEnd: list.atYEnd || list.contentHeight <= list.height
    readonly property real ch: metrics.advanceWidth("0")
    function shown(l) {
        const f = filter.toLowerCase()
        return f === "" || (l.host + " " + l.level + " " + l.text).toLowerCase().includes(f)
    }
    function marked(t) {
        const safe = s => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
        const f = filter
        const at = f === "" ? -1 : t.toLowerCase().indexOf(f.toLowerCase())
        if (at < 0) return safe(t)
        return safe(t.slice(0, at)) + "<font color=\"" + Theme.accentText + "\"><b>" + safe(t.slice(at, at + f.length)) + "</b></font>" + safe(t.slice(at + f.length))
    }

    implicitWidth: 640
    implicitHeight: 280
    radius: Theme.radiusMd
    color: Theme.termBackground
    border.width: Theme.lineHair
    border.color: Theme.border
    clip: true

    FontMetrics { id: metrics; font.family: Theme.styles.code.family; font.pixelSize: Theme.styles.code.pixelSize }

    Item {
        id: head
        width: parent.width
        height: Theme.control + 2
        Label { x: Theme.space3; anchors.verticalCenter: parent.verticalCenter; text: root.title; textStyle: "caption"; color: Theme.textMuted }
        Rectangle {
            anchors { right: parent.right; rightMargin: Theme.space1; verticalCenter: parent.verticalCenter }
            width: 200
            height: 28
            radius: Theme.radiusSm
            color: Theme.surfaceSunken
            border.width: Theme.lineHair
            border.color: search.activeFocus ? Theme.focus : Theme.border
            Icon { id: lens; x: Theme.space2; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 14; color: Theme.textFaint }
            TextInput {
                id: search
                anchors { left: lens.right; leftMargin: Theme.space1; right: parent.right; rightMargin: Theme.space2; verticalCenter: parent.verticalCenter }
                font.family: Theme.sans
                font.pixelSize: Theme.styles.caption.pixelSize
                color: Theme.text
                selectionColor: Theme.termSelection
                clip: true
                Label { visible: !search.text && !search.activeFocus; text: "Filter"; textStyle: "caption"; color: Theme.textFaint }
            }
        }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: Theme.lineHair; color: Theme.border }
    }

    ListView {
        id: list
        anchors { top: head.bottom; left: parent.left; right: parent.right; bottom: parent.bottom }
        topMargin: Theme.space1
        bottomMargin: Theme.space1
        clip: true
        model: root.lines
        boundsBehavior: Flickable.StopAtBounds
        property bool follow: true
        onMovementEnded: follow = root.atEnd
        onCountChanged: if (follow) Qt.callLater(positionViewAtEnd)
        Component.onCompleted: positionViewAtEnd()
        delegate: Item {
            id: line
            required property string time
            required property string host
            required property string level
            required property string text
            readonly property bool keep: root.shown(line)
            readonly property color tone: level === "error" ? Theme.error : level === "warning" ? Theme.warning : Theme.textFaint
            width: ListView.view.width
            height: keep ? body.implicitHeight + 2 : 0
            visible: keep
            HoverHandler { id: hover }
            Rectangle { anchors.fill: parent; color: hover.hovered ? Theme.surface : "transparent" }
            Row {
                id: body
                x: Theme.space3
                y: 1
                spacing: Theme.space3
                Label { width: 8 * root.ch; text: line.time; textStyle: "code"; color: Theme.textFaint }
                Label { width: 11 * root.ch; text: line.host; textStyle: "code"; color: Theme.textMuted; elide: Text.ElideRight }
                Label { width: 7 * root.ch; text: line.level; textStyle: "code"; color: line.tone }
                Label {
                    width: list.width - x - 2 * Theme.space3
                    text: root.marked(line.text)
                    textFormat: Text.StyledText
                    textStyle: "code"
                    color: Theme.termForeground
                    wrapMode: Text.WrapAnywhere
                }
            }
        }
    }

    // Back to the newest line, on a ground of its own so the lines do not show through
    Rectangle {
        anchors { right: parent.right; rightMargin: Theme.space3; bottom: parent.bottom; bottomMargin: Theme.space2 }
        width: newest.width
        height: newest.height
        radius: Theme.radiusMd
        color: Theme.surface
        opacity: list.follow ? 0 : 1
        visible: opacity > 0
        transform: Translate { y: list.follow ? 4 : 0; Behavior on y { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } } }
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
        Button {
            id: newest
            text: "Newest"
            iconName: "arrow-down"
            onClicked: { list.follow = true; list.positionViewAtEnd() }
        }
    }
}
