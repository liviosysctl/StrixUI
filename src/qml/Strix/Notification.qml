// A message from the system or an app, top right under the bar.
// urgency "critical": the frame turns to the accent and a hair line drains along the bottom.
// A click anywhere on it, except on one of its actions, sends it away (dismissed); under the pointer the
// name of the app gives way to an x that says so.
// It arrives on its own: it slides in from the edge and is cut in from there like an engraving
// (Engrave). leave(done) folds it into a hair line of light that goes out, then calls done.
import QtQuick

Surface {
    id: root

    property string iconName: "bell"
    /// How much room the symbol has. More where something larger stands in its place, a sign of the owl
    property real symbol: Theme.icon
    property string title
    property string body
    property string time
    property string urgency: "normal"
    /// Labels of up to two actions; action(index) fires when one is pressed.
    property var actions: []
    /// How long the critical line takes to drain, in milliseconds.
    property int timeout: 8000

    signal action(int index)
    signal dismissed()

    /// 1 outside at the edge, 0 standing
    property real away: 1
    /// Folding into the line of light: 0 standing, 1 a line
    property real rift: 0
    /// Arrive as soon as it is made; arrive() comes in again
    property bool auto: true

    function arrive() {
        out.stop()
        rift = 0
        if (Theme.reducedMotion) { away = 0; return }
        coming.restart()
        root.engrave(width, height / 2)
    }
    /// Folds into a line of light, then done() (removing it is the caller's)
    function leave(done) {
        if (out.running) return
        out.done = done || null
        out.restart()
    }

    opacity: 1 - away
    transform: [
        Scale { origin.y: root.height / 2; yScale: 1 - 0.97 * root.rift },
        Translate { x: root.away * Theme.space6 }
    ]
    Component.onCompleted: if (auto) arrive()

    NumberAnimation { id: coming; target: root; property: "away"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    SequentialAnimation {
        id: out
        property var done: null
        NumberAnimation { target: root; property: "rift"; to: 1; duration: Theme.durRift; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeIn }
        NumberAnimation { target: root; property: "away"; to: 1; duration: Theme.durFast }
        ScriptAction { script: { if (out.done) out.done(); out.done = null } }
    }

    implicitWidth: 320
    implicitHeight: Math.max(col.implicitHeight, root.symbol) + 2 * Theme.space3
    elevation: "panel"
    borderColor: urgency === "critical" ? Theme.alert : Theme.glassEdge
    clip: true

    // The symbol plays its motion once when the message has slid in (the bell rings), and again under the pointer.
    Icon {
        id: icon
        x: Theme.space3
        y: Theme.space3 + (Theme.styles.label.lineHeight - Theme.icon) / 2
        name: root.iconName
        hovered: here.hovered
        color: root.urgency === "critical" ? Theme.alertText : Theme.textMuted
    }

    HoverHandler { id: here; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        onTapped: point => {
            const at = buttons.mapFromItem(root, point.position)
            if (!buttons.visible || !buttons.contains(at)) root.dismissed()
        }
    }
    Timer { interval: Theme.durSlow; running: true; onTriggered: if (!Theme.reducedMotion) icon.play() }

    Column {
        id: col
        x: Theme.space3 + root.symbol + Theme.space2
        // Few words stand in the middle beside a large symbol
        y: Theme.space3 + Math.max(0, (root.symbol - implicitHeight) / 2)
        width: parent.width - x - Theme.space3
        // Only the title shares its line with the time
        Label { width: parent.width - Math.max(stamp.implicitWidth, Theme.icon) - Theme.space2; text: root.title; textStyle: "label"; elide: Text.ElideRight }
        Label { visible: text !== ""; width: parent.width; text: root.body; textStyle: "caption"; color: Theme.textMuted; wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight }
        Row {
            id: buttons
            visible: root.actions.length > 0
            spacing: Theme.space2
            topPadding: Theme.space2
            Repeater {
                model: root.actions
                Button { text: modelData; variant: index === 0 ? "default" : "quiet"; onClicked: root.action(index) }
            }
        }
    }

    Label {
        id: stamp
        anchors.right: parent.right
        anchors.rightMargin: Theme.space3
        y: col.y
        text: root.time
        textStyle: "micro"
        color: Theme.textFaint
        opacity: here.hovered ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }
    Icon {
        anchors.right: parent.right
        anchors.rightMargin: Theme.space3
        y: col.y + (Theme.styles.label.lineHeight - Theme.icon) / 2
        name: "x"
        tinted: false
        color: Theme.text
        opacity: here.hovered ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }

    // The line of light it folds into
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: Theme.text
        opacity: Math.min(1, root.rift * 1.4) * 0.8
        visible: opacity > 0.01
    }
    Echo { radius: root.radius }

    Rectangle {
        visible: root.urgency === "critical"
        // Between the bends of the corners
        readonly property real run: root.width - 2 * root.radius
        x: root.radius
        anchors.bottom: parent.bottom
        height: Theme.lineBold
        color: Theme.alert
        width: run
        NumberAnimation on width {
            running: root.urgency === "critical" && root.visible
            from: root.width - 2 * root.radius
            to: 0
            duration: root.timeout
        }
    }
}
