// After an effect From Uiverse.io by elijahgummer - https://uiverse.io/elijahgummer/polite-earwig-72
// MIT License, Copyright (c) elijahgummer (Elijah W Gummer)
// Waiting for something that takes long and says nothing, a search in the depth: rings sink into a well.
//   WaitWell { anchors.centerIn: parent; running: index.runs }
// Any size: `width` is the widest ring, a little of its light lies outside.
import QtQuick

Item {
    id: root

    /// Off, it ends its round and stands
    property bool running: true
    property color ink: Theme.light

    implicitWidth: 104
    implicitHeight: implicitWidth
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    Loop { id: loop; running: root.running; duration: 2.1 * Theme.durLoop }
    ShaderEffect {
        anchors.centerIn: parent
        width: 200 * unit
        height: width
        property real side: width
        property real unit: Math.min(root.width, root.height) / 104
        property real way: loop.way
        property color ink: root.ink
        fragmentShader: Qt.resolvedUrl("waitwell.frag.qsb")
    }
}
