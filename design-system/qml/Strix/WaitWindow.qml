// After an effect From Uiverse.io by Vosoone - https://uiverse.io/Vosoone/jolly-sheep-54
// MIT License, Copyright (c) Vosoone (Vosoone)
// Waiting for an app or a page to stand: light runs over a grid into a window, and its content begins to shine.
//   WaitWindow { anchors.fill: parent; running: view.loading }
// Any size, also a wide or a tall one: the window stands in the middle, the grid fills the rest and runs out
// towards the edges. On a plate that clips it, `fade: false` lets it run up to them.
import QtQuick

Item {
    id: root

    /// Off, it ends its round and stands
    property bool running: true
    property color ink: Theme.light
    property bool fade: true

    implicitWidth: 320
    implicitHeight: 220
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    Loop { id: loop; running: root.running; duration: 2.9 * Theme.durLoop }
    ShaderEffect {
        anchors.fill: parent
        property size size: Qt.size(width, height)
        // The window and a cell of the grid around it always have room
        property real unit: Math.min(width / 160, height / 140, Math.max(width / 320, height / 220))
        property real way: loop.way
        property real fade: root.fade ? 1 : 0
        property color ink: root.ink
        property color word: Theme.text
        property color ground: Theme.mix(Theme.surface, Theme.text, 0.03)
        fragmentShader: Qt.resolvedUrl("waitwindow.frag.qsb")
    }
}
