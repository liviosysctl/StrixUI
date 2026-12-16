// A group of settings on a card of glass: its title, at most a word or one control at the right of
// the title, and the rows under it, which part themselves by hair lines; the last draws none.
// Settings sets its groups in two columns (the page of the shell).
//   SettingGroup { title: "Wi-Fi"; summary: "On"
//       SettingRow { title: "Find networks"; Switch { } }
//       SettingRow { title: "Tailscale"; Switch { } } }
import QtQuick

Surface {
    id: root

    property string title
    property string summary
    property alias aside: aside.data
    default property alias rows: body.data

    elevation: "none"
    width: parent ? parent.width : implicitWidth
    implicitWidth: 360
    implicitHeight: body.y + body.height + Theme.space2
    height: implicitHeight

    Item {
        id: head
        x: Theme.space4
        y: Theme.space3
        width: parent.width - 2 * Theme.space4
        visible: root.title !== "" || root.summary !== "" || aside.childrenRect.width > 0
        height: visible ? Math.max(name.implicitHeight, aside.height) : 0
        Label {
            id: name
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width - aside.width - word.implicitWidth - 2 * Theme.space2)
            text: root.title
            textStyle: "subtitle"
            elide: Text.ElideRight
        }
        Label {
            id: word
            anchors.right: aside.left
            anchors.rightMargin: aside.width > 0 ? Theme.space2 : 0
            anchors.verticalCenter: parent.verticalCenter
            visible: root.summary !== ""
            text: root.summary
            textStyle: "caption"
            color: Theme.textMuted
        }
        Item {
            id: aside
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: childrenRect.width
            height: childrenRect.height
        }
    }

    Column {
        id: body
        x: Theme.space4
        y: head.visible ? head.y + head.height + Theme.space1 : Theme.space2
        width: parent.width - 2 * Theme.space4
        // The last row that shows draws no line under it
        onPositioningComplete: {
            let last = null
            for (const c of children) if (c.visible && c.height > 0) last = c
            for (const c of children) if (c.last !== undefined) c.last = c === last
        }
    }
}
