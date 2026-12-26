// After an effect From Uiverse.io by SelfMadeSystem - https://uiverse.io/SelfMadeSystem/pretty-treefrog-77
// MIT License, Copyright (c) SelfMadeSystem (SelfMadeSystem)
// The owl of Strix, drawn as lines: for the start of something, an app or a first page. While one waits the line
// leaves and comes back, and its eyes are open in between.
//   WaitOwl { anchors.centerIn: parent; running: !app.ready }
// Once: it is drawn from nothing, the eyes open last, and it says when it is done and stands there:
//   WaitOwl { once: true; onDone: window.enter() }      // again() draws it anew
// Any size; `line` is the width of the line as a share of the drawing, thicker where the owl is small.
import QtQuick

Item {
    id: root

    /// Off, it ends its round and stands there whole, awake
    property bool running: true
    /// Drawn one time instead of again and again
    property bool once: false
    property color ink: Theme.light
    property color eye: Theme.accent
    property real line: Math.max(3, 420 / Math.max(1, height))

    /// The one drawing is done. Under reduced motion at once
    signal done()
    function again() { if (once) drawing.restart() }

    implicitWidth: 96
    implicitHeight: 168
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    /// Where the one drawing is
    property real drawn: 0
    NumberAnimation {
        id: drawing
        target: root
        property: "drawn"
        from: 0; to: 1
        duration: 1.7 * Theme.durLoop
        running: root.once && root.running
        onFinished: root.done()
    }
    Loop { id: loop; running: root.running && !root.once; duration: 2.3 * Theme.durLoop }

    ShaderEffect {
        anchors.centerIn: parent
        // Room for the light of its line
        width: 146 * unit
        height: 234 * unit
        property size size: Qt.size(width, height)
        property real unit: Math.min(root.width / 118, root.height / 206)
        property real way: root.once ? root.drawn : loop.way
        property real once: root.once ? 1 : 0
        property real awake: root.once || loop.moves ? 0 : 1
        Behavior on awake { NumberAnimation { duration: Theme.durSlow } }
        property real line: root.line
        property color ink: root.ink
        property color eye: root.eye
        fragmentShader: Qt.resolvedUrl("waitowl.frag.qsb")
    }
}
