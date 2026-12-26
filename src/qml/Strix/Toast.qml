// What was just done, in a few words, with the way back beside it. The moon wanes as the time for that runs out;
// under the pointer, and while the button has the keyboard, it stands still. Ctrl Z does the same as the button.
//   Toast { id: toast }
//   toast.show("Notes is archived", () => restore())      // with Undo
//   toast.show("Copied")                                  // only the word, and gone sooner
// One at a window: a new one takes the place of the one before.
import QtQuick
import QtQuick.Templates as T

T.Popup {
    id: control

    property string text
    /// What brings it back, null where nothing can
    property var undo: null
    /// How long it stays, in milliseconds: with a way back, and without one
    property int life: 6000
    property int glance: 2200
    /// How much of the time is left, 1 to 0
    property real left: 1
    property real away: 1

    function show(text, undo) {
        waning.stop()
        control.text = text
        control.undo = undo || null
        control.left = 1
        control.open()
        waning.duration = control.undo ? control.life : control.glance
        waning.start()
    }
    function takeBack() {
        const back = control.undo
        control.undo = null
        control.close()
        if (back) back()
    }

    parent: T.Overlay.overlay
    z: 1
    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: parent ? parent.height - height - Theme.space5 + away * Theme.space6 : 0
    padding: Theme.space2
    leftPadding: Theme.space4
    rightPadding: undo ? Theme.space2 : Theme.space4
    // The template counts no size of its own from what it holds
    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    height: Theme.control + 2 * Theme.space2
    closePolicy: T.Popup.NoAutoClose

    NumberAnimation {
        id: waning
        target: control
        property: "left"
        from: 1
        to: 0
        paused: running && (here.hovered || back.activeFocus)
        onFinished: control.close()
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "away"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { property: "opacity"; to: 1; duration: Theme.durFast }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "away"; to: 1; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeIn }
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeIn }
        }
    }
    opacity: 0

    background: Surface { inset: Theme.space2; HoverHandler { id: here } }

    contentItem: Row {
        spacing: Theme.space3
        Accessible.role: Accessible.AlertMessage
        Accessible.name: control.text
        // A figure of the time and not a motion; under reduced motion it goes in quarters
        Phase { visible: !!control.undo; width: Theme.icon; anchors.verticalCenter: parent.verticalCenter; full: Theme.reducedMotion ? Math.ceil(control.left * 4) / 4 : control.left }
        Label { text: control.text; anchors.verticalCenter: parent.verticalCenter }
        Button { id: back; visible: !!control.undo; text: "Undo"; onClicked: control.takeBack() }
        Shortcut { enabled: control.opened && !!control.undo; sequences: [StandardKey.Undo]; onActivated: control.takeBack() }
    }
}
