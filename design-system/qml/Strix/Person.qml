// Who did it or who it is for: Person { name: "Livio"; note: "owner" }. A program (a bot, an agent, an automation) is
// bot: true and gets a square with the bot symbol, so a person and a program never look alike. Never a photo.
import QtQuick

Row {
    id: root

    property string name
    property string note
    property bool bot: false
    /// Only the mark, for a timeline or a stack of people
    property bool markOnly: false
    property int size: 20

    spacing: Theme.space2

    Avatar { name: root.name; bot: root.bot; size: root.size; anchors.verticalCenter: parent.verticalCenter }
    Label { visible: !root.markOnly; text: root.name; anchors.verticalCenter: parent.verticalCenter }
    Label { visible: !root.markOnly && root.note !== ""; text: root.note; textStyle: "caption"; color: Theme.textFaint; anchors.verticalCenter: parent.verticalCenter }
}
