// The particulars of one thing on a plate that comes in from the right over the window: the list it was opened from
// stays where it was. Escape or a press beside it closes it, and the keyboard goes back to where it was.
//   SideSheet { id: sheet; title: "Raise the timeout"; caption: "Ada, 1 h ago"; Diff { width: parent.width; view: sheet.view } }
//   sheet.open()
// What it holds stands in one column that scrolls: Up and Down, Page Up and Page Down, Home and End move it. Something
// long in it (Diff) takes the `view` and makes only what is in sight.
import QtQuick
import QtQuick.Templates as T

T.Popup {
    id: control

    property string title
    property string caption
    /// As wide as this where the window has the room
    property real wide: 720
    default property alias content: col.data
    /// Beside the button that closes it
    property alias tools: tools.data
    readonly property alias view: flick
    /// 1 outside at the edge, 0 standing
    property real away: 1

    /// Back to its beginning, as something else is shown in it
    function top() { rolling.stop(); flick.contentY = 0 }

    parent: T.Overlay.overlay
    width: parent ? Math.min(wide, parent.width - 2 * Theme.space2) : wide
    height: parent ? parent.height - 2 * Theme.space2 : 0
    x: parent ? parent.width - (width + Theme.space2) * (1 - away) : 0
    y: Theme.space2
    modal: true
    focus: true
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

    enter: Transition { NumberAnimation { property: "away"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    exit: Transition { NumberAnimation { property: "away"; to: 1; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeIn } }

    T.Overlay.modal: Rectangle {
        color: Theme.scrim
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
    }

    background: Surface { stage: true }

    contentItem: FocusScope {
        id: inside
        focus: true

        // What the keyboard goes to is scrolled into sight
        readonly property Item held: Window.activeFocusItem
        onHeldChanged: {
            for (let p = held; p; p = p.parent) if (p === col) {
                const y = held.mapToItem(col, 0, 0).y
                if (y < flick.contentY || y + Math.min(held.height, flick.height) > flick.contentY + flick.height) flick.roll(y - Theme.space2)
                return
            }
        }

        Item {
            id: head
            width: parent.width
            height: words.y + words.height + Theme.space3
            Column {
                id: words
                x: Theme.space4
                y: Theme.space4
                width: aside.x - x - Theme.space3
                spacing: Theme.space1
                Label { width: parent.width; text: control.title; textStyle: "heading"; wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight }
                Label { visible: text !== ""; width: parent.width; text: control.caption; color: Theme.textMuted; elide: Text.ElideRight }
            }
            Row {
                id: aside
                anchors { right: parent.right; rightMargin: Theme.space3; top: parent.top; topMargin: Theme.space3 }
                spacing: Theme.space1
                Row { id: tools; spacing: Theme.space1 }
                IconButton { id: close; iconName: "x"; Accessible.name: "Close"; onClicked: control.close(); ToolTip { text: "Close"; y: close.height + Theme.space1; visible: close.hovered } }
            }
        }

        Flickable {
            id: flick
            focus: true
            anchors { top: head.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: Theme.space1 }
            contentWidth: width
            contentHeight: col.height + Theme.space3
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            T.ScrollBar.vertical: ScrollBar { }

            function roll(to) {
                rolling.stop()
                rolling.to = Math.max(0, Math.min(Math.max(0, contentHeight - height), to))
                rolling.start()
            }
            NumberAnimation { id: rolling; target: flick; property: "contentY"; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }

            Keys.onPressed: event => {
                const from = rolling.running ? rolling.to : contentY, step = 3 * Theme.control
                const to = ({ [Qt.Key_Down]: from + step, [Qt.Key_Up]: from - step, [Qt.Key_PageDown]: from + 0.9 * height, [Qt.Key_PageUp]: from - 0.9 * height, [Qt.Key_Home]: 0, [Qt.Key_End]: contentHeight })[event.key]
                if (to === undefined) return
                roll(to)
                event.accepted = true
            }

            Column {
                id: col
                x: Theme.space3
                width: flick.width - 2 * Theme.space3
                spacing: Theme.space3
            }
        }
    }
}
