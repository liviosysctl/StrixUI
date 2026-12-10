// The things one thing points to, as rows under it:
//   References { model: [{ iconName: "ticket", text: "#142 Forgejo mirror fails", note: "Ticket in Forgejo" }]; onActivated: (ref) => open(ref) }
// stale: the service behind it cannot be reached; the row keeps its place and says "last state".
pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    /// Entries: { iconName, text, note, stale }
    property var model: []
    signal activated(var ref)

    implicitWidth: 360
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: root.width
        Repeater {
            model: root.model
            Item {
                id: row
                required property var modelData
                required property int index
                width: root.width
                height: Theme.control
                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: root.activated(row.modelData) }
                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radiusSm
                    color: hover.hovered ? Theme.surfaceRaised : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                    Echo { }
                }
                Icon { id: kind; x: Theme.space2; anchors.verticalCenter: parent.verticalCenter; name: row.modelData.iconName; hovered: hover.hovered }
                Label {
                    id: name
                    anchors { left: kind.right; leftMargin: Theme.space2; verticalCenter: parent.verticalCenter }
                    width: Math.min(implicitWidth, row.width - x - note.implicitWidth - 3 * Theme.space3 - Theme.icon)
                    text: row.modelData.text
                    elide: Text.ElideRight
                }
                Label {
                    id: note
                    anchors { left: name.right; leftMargin: Theme.space2; verticalCenter: parent.verticalCenter }
                    text: row.modelData.stale ? (row.modelData.note ? row.modelData.note + ", last state" : "Last state") : row.modelData.note ?? ""
                    textStyle: "caption"
                    color: row.modelData.stale ? Theme.warning : Theme.textFaint
                }
                Icon {
                    anchors { right: parent.right; rightMargin: Theme.space2; verticalCenter: parent.verticalCenter }
                    name: "arrow-up-right"
                    color: Theme.text
                    opacity: hover.hovered ? 1 : 0
                    transform: Translate { x: hover.hovered ? 0 : -4; Behavior on x { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } } }
                    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                }
                Rectangle { visible: row.index < root.model.length - 1; anchors.bottom: parent.bottom; x: Theme.space2; width: parent.width - 2 * Theme.space2; height: Theme.lineHair; color: Theme.border }
            }
        }
    }
}
