// A framed block with a serif title and one line of text. interactive: it lights up under the pointer
// and rises toward it, a band of light following the pointer across it. It is a well on the plate
// it stands on, not a plate of its own.
import QtQuick

Rectangle {
    id: root

    property string title
    property string text
    property bool interactive: false
    default property alias content: extra.data
    signal clicked()

    implicitWidth: 240
    implicitHeight: col.implicitHeight + 2 * Theme.space3
    radius: Theme.radiusMd
    color: interactive && hover.hovered ? Theme.alpha(Theme.text, 0.07) : Theme.alpha(Theme.text, 0.04)
    border.width: Theme.lineHair
    border.color: interactive && hover.hovered ? Theme.borderStrong : Theme.glassEdge
    Behavior on border.color { ColorAnimation { duration: Theme.durFast } }
    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    HoverHandler { id: hover; enabled: root.interactive; cursorShape: Qt.PointingHandCursor }
    transform: Translate { x: lift.dx; y: lift.dy }
    Lift { id: lift; kind: "lift"; target: root; active: root.interactive }
    Echo { radius: root.radius }
    // The light of the pointer on the risen card
    Item {
        anchors { fill: parent; margins: root.radius / 2 }
        clip: true
        visible: lift.rise > 0.01
        opacity: 0.5 * lift.rise
        Rectangle {
            width: parent.width * 0.6
            height: parent.height * 3
            y: -parent.height
            x: hover.point.position.x - width / 2 - parent.x
            rotation: 18
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.alpha(Theme.text, 0) }
                GradientStop { position: 0.5; color: Theme.alpha(Theme.text, 0.07) }
                GradientStop { position: 1; color: Theme.alpha(Theme.text, 0) }
            }
        }
    }
    TapHandler { enabled: root.interactive; onTapped: root.clicked() }

    Column {
        id: col
        x: Theme.space3
        y: Theme.space3
        width: parent.width - 2 * Theme.space3
        spacing: Theme.space1
        Label { visible: root.title !== ""; text: root.title; textStyle: "subtitle"; width: parent.width; elide: Text.ElideRight }
        Label { visible: root.text !== ""; text: root.text; textStyle: "caption"; color: Theme.textMuted; width: parent.width; wrapMode: Text.WordWrap }
        Item { id: extra; width: parent.width; implicitHeight: childrenRect.height; height: implicitHeight }
    }
}
