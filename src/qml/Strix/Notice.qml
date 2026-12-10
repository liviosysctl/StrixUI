// The state of a view in one line, at the top of what it is about:
//   Notice { kind: "offline"; text: "Showing the state from 11:32."; action: "Retry"; onTriggered: reconnect() }
// kind: offline, error, info, done. The word comes first and is always there; the colour only helps. Never a box.
// word names it more closely than the kind does: "Not saved", "Read only", "Deployed".
import QtQuick

Item {
    id: root

    property string kind: "info"
    property string word: look.word
    property string text
    /// The one thing that can be done about it, or ""
    property string action
    signal triggered()

    readonly property var look: ({
        offline: { word: "Offline", icon: "wifi-off", ink: Theme.warning },
        error: { word: "Error", icon: "circle-alert", ink: Theme.error },
        info: { word: "Note", icon: "info", ink: Theme.info },
        done: { word: "Done", icon: "circle-check", ink: Theme.success }
    })[kind] ?? ({ word: "", icon: "info", ink: Theme.info })

    implicitWidth: 480
    implicitHeight: Math.max(Theme.control, line.implicitHeight + 2 * Theme.space2)

    Row {
        id: line
        width: parent.width - x - (button.visible ? button.width + Theme.space2 : 0)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.space2
        Icon { name: root.look.icon; color: root.look.ink; anchors.verticalCenter: parent.verticalCenter }
        Label { text: root.word + "."; textStyle: "label"; color: root.look.ink; anchors.verticalCenter: parent.verticalCenter }
        Label { width: line.width - x; text: root.text; color: Theme.textMuted; wrapMode: Text.WordWrap; anchors.verticalCenter: parent.verticalCenter }
    }
    Button { id: button; visible: root.action !== ""; text: root.action; variant: "quiet"; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; onClicked: root.triggered() }
}
