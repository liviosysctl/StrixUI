// A view with nothing in it yet, where the content would be:
//   EmptyState { title: "Nothing is broken."; text: "New tickets from Gatus and from you land here."; action: "New ticket" }
// The title says what is so in one calm sentence, the text what can be done next. At most one button.
import QtQuick

Item {
    id: root

    property string title
    property string text
    property string action
    signal triggered()

    implicitWidth: 360
    implicitHeight: col.implicitHeight + 2 * Theme.space6

    Column {
        id: col
        anchors.centerIn: parent
        width: Math.min(parent.width - 2 * Theme.space4, 360)
        spacing: Theme.space2
        Rule { width: 96; anchors.horizontalCenter: parent.horizontalCenter }
        Item { width: 1; height: Theme.space2 }
        Label { width: parent.width; text: root.title; textStyle: "aside"; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
        Label { width: parent.width; text: root.text; color: Theme.textMuted; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
        Item { visible: root.action !== ""; width: 1; height: Theme.space2 }
        Button { visible: root.action !== ""; text: root.action; anchors.horizontalCenter: parent.horizontalCenter; onClicked: root.triggered() }
    }
}
