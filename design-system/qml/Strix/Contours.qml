// An empty page as a map without a name: lines of height in the light of the hour, one sentence that says
// what is so, one that says how it goes on, and at most one thing to do.
//   Contours { anchors.fill: parent; title: "Nothing left for today"; text: "Tomorrow starts with two to-dos."
//              action: "Write a to-do"; onTriggered: todos.write() }
// It fills a page or the plate that would hold the content. In a list or a panel: EmptyState.
import QtQuick

Item {
    id: root

    property string title
    property string text
    property string action
    signal triggered()

    implicitWidth: 480
    implicitHeight: 250

    ShaderEffect {
        anchors.fill: parent
        property size size: Qt.size(width, height)
        // As far to the left or the right as the sun or the moon stands in the picture
        property point from: Qt.point(Math.max(0.14, Math.min(0.86, Theme.lightAt.x)), 0.12)
        property vector4d words: Qt.vector4d(said.x + said.width / 2, said.y + said.height / 2, title.contentWidth / 2, said.height / 2)
        property real power: Theme.lightPower
        property color ink: Theme.light
        fragmentShader: Qt.resolvedUrl("contours.frag.qsb")
    }

    Column {
        id: said
        // Under the brightest lines, and never closer to the edge than a plate pads
        y: Math.min(root.height - height - Theme.space5, 0.68 * root.height - height / 2)
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width - 2 * Theme.space4, 420)
        Label { id: title; width: parent.width; text: root.title; textStyle: "subtitle"; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
        Label { width: parent.width; visible: text !== ""; text: root.text; color: Theme.textMuted; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
        Item { visible: root.action !== ""; width: 1; height: Theme.space3 }
        Button { visible: root.action !== ""; anchors.horizontalCenter: parent.horizontalCenter; text: root.action; onClicked: root.triggered() }
    }
}
