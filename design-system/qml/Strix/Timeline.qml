// What happened to one thing, oldest first: the history of a ticket, an incident, a deploy.
//   Timeline { model: [
//       { kind: "state", iconName: "circle-alert", who: "n8n", text: "opened this from the alert backup-failed", time: "04:12" },
//       { kind: "comment", who: "Livio", text: "commented", time: "09:40", body: "The mirror token ran out." },
//       { kind: "event", iconName: "tag", who: "Livio", text: "added the label incident", time: "09:41" } ] }
// Who did it is always named, a person or a bot: a fix by an agent and one by you never look the same.
pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    /// Entries, oldest first: { kind: comment | event | state, who, bot, text, time, body, iconName }
    property var model: []
    /// The colour of what it stands on, for the gap around each mark
    property color ground: Theme.surface

    implicitWidth: 480
    implicitHeight: col.implicitHeight

    Rectangle { x: 11; y: 12; width: Theme.lineHair; height: Math.max(0, parent.height - 24); color: Theme.border }

    Column {
        id: col
        width: parent.width
        spacing: Theme.space2

        Repeater {
            model: root.model
            Item {
                id: entry
                required property var modelData
                readonly property string kind: modelData.kind ?? "event"
                width: col.width
                height: Math.max(24, words.y + words.height)

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
                    color: root.ground
                    border.width: entry.kind === "state" ? Theme.lineHair : 0
                    border.color: Theme.borderStrong
                    Avatar { visible: entry.kind === "comment"; anchors.centerIn: parent; name: entry.modelData.who; bot: !!entry.modelData.bot; size: 22 }
                    Icon { visible: entry.kind !== "comment"; anchors.centerIn: parent; name: entry.modelData.iconName ?? "message-square"; size: 14; color: entry.kind === "state" ? Theme.text : Theme.textMuted }
                }
                Column {
                    id: words
                    x: 24 + Theme.space3
                    y: 3
                    width: parent.width - x
                    spacing: Theme.space1
                    Item {
                        width: parent.width
                        height: said.height
                        Label {
                            id: said
                            width: parent.width - when.width - Theme.space2
                            text: "<b>" + entry.modelData.who + "</b>" + " " + (entry.modelData.text ?? "")
                            textFormat: Text.StyledText
                            textStyle: entry.kind === "event" ? "caption" : "body"
                            color: Theme.textMuted
                            wrapMode: Text.WordWrap
                        }
                        Label { id: when; anchors.right: parent.right; text: entry.modelData.time ?? ""; textStyle: "code"; font.pixelSize: 12; color: Theme.textFaint }
                    }
                    Rectangle {
                        visible: entry.kind === "comment" && (entry.modelData.body ?? "") !== ""
                        width: parent.width
                        height: visible ? quote.implicitHeight + 2 * Theme.space2 : 0
                        radius: Theme.radiusMd
                        color: "transparent"
                        border.width: Theme.lineHair
                        border.color: Theme.border
                        Label { id: quote; x: Theme.space3; y: Theme.space2; width: parent.width - 2 * Theme.space3; text: entry.modelData.body ?? ""; wrapMode: Text.WordWrap }
                    }
                }
            }
        }
    }
}
