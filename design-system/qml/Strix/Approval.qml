// Something waits for your yes: a deploy, a merge, a cleanup that an automation or an agent wants to do.
//   Approval {
//       asker: "GLaDOS"; bot: true; seconds: 300
//       title: "Deploy Forgejo 13.0.2 to git-01"; text: "The instance restarts; pushes wait for about 20 seconds."
//       verb: "Deploy"; outcomes: ({ approved: "Deployed at 11:42.", denied: "Declined. Nothing changed.", expired: "Expired. Nothing changed." })
//       onDecided: (answer) => backend.answer(id, answer)
//   }
// The time left runs down as a line in the accent along the lower edge. After a decision the buttons give way to the
// outcome; the card stays as a record. Who asks is a Person; a request that destroys something says so in the text.
import QtQuick

Rectangle {
    id: root

    property string asker
    property bool bot: false
    property string title
    property string text
    /// The verb of the action, on the primary button
    property string verb: "Approve"
    /// The time to answer in seconds; 0 waits for ever
    property int seconds: 0
    /// Sentences shown afterwards, by decision: approved, denied, expired
    property var outcomes: ({})
    /// pending, approved, denied, expired
    property string decision: "pending"
    signal decided(string answer)

    property int remaining: seconds
    readonly property bool pending: decision === "pending"
    function decide(d) {
        if (!pending) return
        decision = d
        decided(d)
    }

    implicitWidth: 520
    implicitHeight: col.implicitHeight + 2 * Theme.space3
    radius: Theme.radiusMd
    color: Theme.surface
    border.width: Theme.lineHair
    border.color: pending ? Theme.borderStrong : Theme.border
    Behavior on border.color { ColorAnimation { duration: Theme.durBase } }
    clip: true

    Timer {
        running: root.pending && root.seconds > 0
        interval: 1000
        repeat: true
        onTriggered: if (--root.remaining <= 0) root.decide("expired")
    }

    Column {
        id: col
        x: Theme.space4
        y: Theme.space3
        width: parent.width - 2 * Theme.space4
        spacing: Theme.space2

        Item {
            width: parent.width
            height: who.height
            Person { id: who; name: root.asker; bot: root.bot; note: "asks"; size: 18 }
            Label {
                visible: root.pending && root.seconds > 0
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: Math.floor(root.remaining / 60) + ":" + String(root.remaining % 60).padStart(2, "0") + " left"
                textStyle: "micro"
                color: Theme.textMuted
            }
        }
        Label { width: parent.width; text: root.title; textStyle: "heading"; color: root.decision === "denied" || root.decision === "expired" ? Theme.textMuted : Theme.text; wrapMode: Text.WordWrap }
        Label { visible: root.text !== ""; width: parent.width; text: root.text; color: Theme.textMuted; wrapMode: Text.WordWrap }
        Item {
            width: parent.width
            height: Theme.control + Theme.space1
            Row {
                visible: root.pending
                y: Theme.space1
                spacing: Theme.space1
                Button { text: root.verb; variant: "primary"; onClicked: root.decide("approved") }
                Button { text: "Decline"; onClicked: root.decide("denied") }
            }
            Row {
                visible: !root.pending
                y: Theme.space1
                height: Theme.control
                spacing: Theme.space1
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.decision === "approved" ? "circle-check" : root.decision === "denied" ? "circle-x" : "clock"
                }
                Label { anchors.verticalCenter: parent.verticalCenter; text: root.outcomes[root.decision] ?? ""; textStyle: "caption"; color: Theme.textMuted }
            }
        }
    }

    Rectangle {
        // Between the bends of the corners
        readonly property real run: parent.width - 2 * root.radius
        x: root.radius
        anchors.bottom: parent.bottom
        height: Theme.lineBold
        width: root.seconds > 0 ? run * root.remaining / root.seconds : run
        color: Theme.accent
        opacity: root.pending ? 1 : 0
        Behavior on width { NumberAnimation { duration: Theme.durSlow } }
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
    }
}
