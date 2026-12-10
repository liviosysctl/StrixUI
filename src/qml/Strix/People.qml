// Several people at once: the marks overlap and a note says how many or who.
//   People { model: [{ name: "Livio" }, { name: "Alex" }, { name: "GLaDOS", bot: true }]; note: "3 playing" }
pragma ComponentBehavior: Bound

import QtQuick

Row {
    id: root

    /// Entries: { name, bot }
    property var model: []
    property string note
    property int size: 20
    property color ground: Theme.surface

    spacing: Theme.space2

    Row {
        spacing: -root.size / 4
        anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: root.model
            Rectangle {
                id: gap
                required property var modelData
                width: root.size + 4
                height: width
                radius: gap.modelData.bot ? Theme.radiusSm + 2 : width / 2
                color: root.ground
                Avatar { anchors.centerIn: parent; name: gap.modelData.name; bot: !!gap.modelData.bot; size: root.size }
            }
        }
    }
    Label { visible: root.note !== ""; text: root.note; textStyle: "caption"; color: Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
}
