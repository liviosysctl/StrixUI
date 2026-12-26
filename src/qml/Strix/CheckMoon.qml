// A check as a moon: new while it waits, filling while it runs, full when it passed. A word stands beside it, always:
// the moon alone does not say what is wrong. With a name it is the whole entry of a list, with its steps as strokes
// and room for what one can do about it.
//   CheckMoon { status: "passed" }
//   CheckMoon { status: "running"; progress: 0.4; word: "Runs, step 2 of 4" }
//   CheckMoon { name: "Tests"; about: "on every push"; status: "failed"; progress: 0.3; steps: ["Fetch", "Build", "Test"]
//               Button { text: "Run" } }
pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    /// waiting, running, passed, failed
    property string status: "waiting"
    /// How far it is, 0 to 1; a failed one keeps the share it came to
    property real progress: 0
    property string word: ({ waiting: "Waits", running: "Runs", passed: "Passed", failed: "Failed" })[status] ?? ""

    property string name
    property string about
    /// The names of its steps, all of the same share
    property var steps: []
    /// Beside the word, at the right: a button
    default property alias tools: tools.data

    readonly property bool failed: status === "failed"
    readonly property bool entry: name !== ""
    readonly property real full: status === "passed" ? 1 : status === "waiting" ? 0 : Math.max(0, Math.min(1, progress))
    /// How far the moon is on the screen
    property real shown: 0
    // A step is a motion; a figure that goes on by itself is followed as it comes
    function follow() {
        if (going.running) return
        if (Math.abs(full - shown) < 0.05) shown = full; else going.restart()
    }
    onFullChanged: follow()
    Component.onCompleted: shown = full
    NumberAnimation { id: going; target: root; property: "shown"; to: root.full; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut; onFinished: root.follow() }

    implicitWidth: entry ? 560 : said.x + said.implicitWidth
    implicitHeight: entry ? stepRow.y + (steps.length > 0 ? stepRow.height + Theme.space3 : 0) : Math.max(moon.height, said.height)

    Accessible.role: Accessible.StaticText
    Accessible.name: (entry ? name + ", " : "") + word

    Phase {
        id: moon
        y: root.entry ? Theme.space3 + (words.height - height) / 2 : (root.height - height) / 2
        width: root.entry ? 24 : Theme.icon
        full: root.shown
        // How far it came before it went wrong stays to be seen
        ink: root.failed ? Theme.error : Theme.light
        ring: root.failed ? Theme.error : Theme.alpha(Theme.light, 0.6)
        glow: root.failed ? 0 : 1
    }

    Column {
        id: words
        visible: root.entry
        x: moon.width + Theme.space4
        y: Theme.space3
        width: Math.max(0, said.x - x - Theme.space4)
        Label { width: parent.width; text: root.name; textStyle: "heading"; elide: Text.ElideRight }
        Label { visible: text !== ""; width: parent.width; text: root.about; textStyle: "caption"; color: Theme.textMuted; elide: Text.ElideRight }
    }

    Label {
        id: said
        // All words of a list begin at one line, as far as they are short enough
        x: root.entry ? root.width - tools.width - Theme.space4 - Math.max(implicitWidth, 150) : moon.width + Theme.space2
        anchors.verticalCenter: root.entry ? words.verticalCenter : parent.verticalCenter
        text: root.word
        color: root.failed ? Theme.error : root.entry ? Theme.textMuted : Theme.text
    }
    Row {
        id: tools
        anchors { right: parent.right; verticalCenter: words.verticalCenter }
        spacing: Theme.space1
    }

    Row {
        id: stepRow
        visible: root.entry && root.steps.length > 0
        x: words.x
        y: words.y + words.height + Theme.space3
        width: root.width - x
        spacing: Theme.space2
        Repeater {
            model: root.steps
            Column {
                id: step
                required property string modelData
                required property int index
                /// How much of this step is done
                readonly property real part: Math.max(0, Math.min(1, root.shown * root.steps.length - index))
                width: (stepRow.width - (root.steps.length - 1) * stepRow.spacing) / root.steps.length
                spacing: Theme.space1
                Ruler { width: parent.width; height: Theme.space2; still: 1; pitch: 5; high: step.part > 0 ? step.part : -0.1; ink: root.failed && step.part < 1 ? Theme.error : Theme.light }
                Label {
                    width: parent.width
                    text: step.modelData
                    textStyle: "caption"
                    color: step.part > 0 ? Theme.text : Theme.textFaint
                    elide: Text.ElideRight
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                }
            }
        }
    }
}
