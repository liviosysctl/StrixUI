// The symbol and the words of a Button in the middle of one of its drawings (ButtonFace).
import QtQuick

Row {
    id: root

    /// The drawing they stand on
    required property ButtonFace of
    property alias ink: label.color
    /// The colour of the symbol. It fades to it by itself: a value that moves would hold it up
    property color sign: label.color

    anchors.centerIn: parent
    spacing: Theme.space2
    Icon {
        id: icon
        visible: name !== ""
        anchors.verticalCenter: parent.verticalCenter
        name: root.of.control.iconName
        color: root.sign
        hovered: root.of.control.hovered
        tinted: false
    }
    Label {
        id: label
        visible: text !== ""
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, root.of.width - root.of.before - root.of.after - (icon.visible ? icon.width + root.spacing : 0))
        text: root.of.control.text
        textStyle: root.of.textStyle
        elide: Text.ElideRight
    }
}
