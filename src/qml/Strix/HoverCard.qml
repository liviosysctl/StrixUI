// More about a thing the pointer rests on: it comes after a moment, and stays while one goes over into it. What it
// says is also to be had by pressing the thing: a keyboard never rests on anything.
//   Label { id: hash; text: "4f1c2aa"; HoverHandler { id: rests }
//           HoverCard { over: rests.hovered; Label { text: "Raise the timeout"; textStyle: "heading" } } }
import QtQuick
import QtQuick.Templates as T

T.Popup {
    id: control

    /// The pointer is on the thing
    property bool over: false
    /// Moments of the hand and not motions: under reduced motion they stay as long. How long the pointer rests before
    /// the card comes, and how long it may be on its way into the card
    property int rest: 280
    property int grace: 240
    default property alias content: col.data

    /// Below the thing, above it where there is no room
    readonly property bool above: {
        if (!parent || !T.Overlay.overlay || !visible) return false
        return parent.mapToItem(null, 0, parent.height).y + Theme.space2 + implicitHeight + Theme.space2 > T.Overlay.overlay.height
    }

    x: parent ? (parent.width - width) / 2 : 0
    y: parent ? (above ? -implicitHeight - Theme.space2 : parent.height + Theme.space2) : 0
    width: 320
    // The template counts no size of its own from what it holds
    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
    margins: Theme.space2
    padding: Theme.space4
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

    onOverChanged: {
        if (over) { going.stop(); if (!visible) coming.restart() }
        else { coming.stop(); if (visible) going.restart() }
    }
    onClosed: { coming.stop(); going.stop() }
    Timer { id: coming; interval: control.rest; onTriggered: if (control.over) control.open() }
    Timer { id: going; interval: control.grace; onTriggered: if (!control.over && !into.hovered) control.close() }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { property: "scale"; from: 0.98; to: 1; duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        }
    }
    exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Theme.durInstant } }

    background: Surface {
        elevation: "window"
        // What lies behind it does not see the pointer: a row there would take the card over
        HoverHandler { id: into; blocking: true; onHoveredChanged: { if (hovered) going.stop(); else if (!control.over) going.restart() } }
    }
    contentItem: Column { id: col; spacing: Theme.space1 }
}
