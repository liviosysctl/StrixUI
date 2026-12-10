// A category someone gave a thing: Tag { text: "incident" }. A sunken well with a "#" in front, so it never reads as a
// state (Badge) or as a link (Reference). interactive: pressing it filters by the tag.
import QtQuick

Rectangle {
    id: root

    property string text
    property bool interactive: false
    signal clicked()

    implicitWidth: row.implicitWidth + 2 * Theme.space2
    implicitHeight: Theme.mark + 2
    radius: Theme.radiusSm
    color: interactive && hover.hovered ? Theme.surfaceRaised : Theme.surfaceSunken
    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    HoverHandler { id: hover; enabled: root.interactive; cursorShape: Qt.PointingHandCursor }
    TapHandler { enabled: root.interactive; onTapped: root.clicked() }

    Row {
        id: row
        anchors.centerIn: parent
        Label { text: "#"; textStyle: "caption"; color: Theme.textFaint }
        Label { text: root.text; textStyle: "caption"; color: hover.hovered ? Theme.text : Theme.textMuted }
    }
}
