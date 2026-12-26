// The owl of Strix for the start of something, an app or a first page: while one waits the line between its whole side
// and its points runs through again and again.
//   WaitOwl { anchors.centerIn: parent; running: !app.ready }
// Once: it comes from nothing, asleep, and wakes up, and it says when it is done and stands there:
//   WaitOwl { once: true; onDone: window.enter() }      // again() draws it anew
// Any size. It is a StrixMark that waits; `drawn`, 0 to 1, is how far the one drawing is.
import QtQuick

StrixMark {
    property alias eye: root.accent
    /// The owl was a pen drawing and this the width of its line. Without effect now, kept for those who set it
    property real line: 0

    id: root
    implicitWidth: 132
    waiting: !once
}
