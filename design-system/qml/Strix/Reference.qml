// A link to another thing, in a line of text: Reference { iconName: "ticket"; text: "#142"; onClicked: open() }
// Symbols of the kinds: ticket, file-text (page), server (host), calendar (event), gamepad-2 (game server), scroll-text (log).
import QtQuick

Item {
    id: root

    property string text
    property string iconName
    signal clicked()

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: root.clicked() }

    Row {
        id: row
        spacing: 3
        readonly property color ink: hover.hovered ? Theme.text : Theme.accentText
        Icon { visible: root.iconName !== ""; name: root.iconName; size: 13; color: row.ink; hovered: hover.hovered; anchors.verticalCenter: parent.verticalCenter }
        Label { text: root.text; color: row.ink; anchors.verticalCenter: parent.verticalCenter; Behavior on color { ColorAnimation { duration: Theme.durFast } } }
    }
}
