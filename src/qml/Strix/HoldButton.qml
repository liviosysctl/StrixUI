// For what cannot be taken back: it is held until it is full, instead of a question in a dialog. Letting go
// stops it and it runs empty. When it is done it says so in its own place.
//   HoldButton { text: "Hold to delete"; done: "Deleted"; onHeld: snapshots.remove() }
// Space and Return can be held as well. For what can be undone a Button is enough.
import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    /// What it says after it was held
    property string done: "Done"
    /// It was held to its end: the only moment at which anything may happen
    signal held()

    /// How long it is held, and how long it says that it is done, in ms. Not motions: they stay under
    /// reduced motion, or a short press would delete
    property int patience: 900
    readonly property int stays: 1500

    property bool finished: false
    property real share: 0
    readonly property bool hand: down || enter
    property bool enter: false
    readonly property bool hot: finished || share > 0.45

    onHandChanged: {
        if (finished) return
        fill.stop()
        back.stop()
        if (hand) fill.start()
        else back.start()
    }
    onActiveFocusChanged: if (!activeFocus) enter = false
    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) { event.accepted = false; return }
        if (!event.isAutoRepeat) enter = true
    }
    Keys.onReleased: event => {
        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) { event.accepted = false; return }
        if (!event.isAutoRepeat) enter = false
    }

    NumberAnimation {
        id: fill
        target: control; property: "share"
        to: 1
        duration: control.patience * (1 - control.share)
        onFinished: {
            control.finished = true
            rest.start()
            control.held()
        }
    }
    NumberAnimation { id: back; target: control; property: "share"; to: 0; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    Timer { id: rest; interval: control.stays; onTriggered: { control.finished = false; back.start() } }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    implicitHeight: Theme.control
    // As wide as the longer of its two words: it does not change its size under the hand
    implicitWidth: Math.max(one.implicitWidth, two.implicitWidth) + 2 * Theme.space4
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled

    Accessible.role: Accessible.Button
    Accessible.name: finished ? done : text

    contentItem: Item {
        component Word: Label {
            anchors.centerIn: parent
            textStyle: "label"
            color: control.hot ? Theme.inkOnAccent : Theme.accentText
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
            Behavior on opacity { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
        Word { id: one; text: control.text; opacity: control.finished ? 0 : 1 }
        Word { id: two; text: control.done; opacity: control.finished ? 1 : 0 }
    }

    background: Rectangle {
        radius: Theme.radiusMd
        color: control.hovered && control.share === 0 ? Theme.accentSoft : "transparent"
        border.width: Theme.lineHair
        border.color: Theme.accent
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
        ShaderEffect {
            anchors.fill: parent
            visible: control.share > 0
            property size size: Qt.size(width, height)
            property real radius: Theme.radiusMd
            property real share: control.share
            property real pitch: 5
            property color ink: Theme.accent
            fragmentShader: Qt.resolvedUrl("hold.frag.qsb")
        }
        FocusRing { target: control; hovers: true }
    }
}
