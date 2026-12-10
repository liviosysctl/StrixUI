// The mark of a person or a program: the initial in a ring, or the bot symbol in a square. Part of Person and People.
import QtQuick

Rectangle {
    id: root

    property string name
    property bool bot: false
    property int size: 20

    implicitWidth: size
    implicitHeight: size
    radius: bot ? Theme.radiusSm : size / 2
    color: Theme.surfaceRaised
    border.width: Theme.lineHair
    border.color: bot ? Theme.borderStrong : Theme.accent

    Label {
        visible: !root.bot
        anchors.centerIn: parent
        text: root.name.length ? root.name[0].toUpperCase() : ""
        textStyle: "micro"
        color: Theme.accentText
    }
    Icon { visible: root.bot; anchors.centerIn: parent; name: "bot"; size: Math.round(root.size * 0.65); color: Theme.textMuted }
}
