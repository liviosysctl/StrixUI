// After an effect From Uiverse.io by terenceodonoghue - https://uiverse.io/terenceodonoghue/rare-cow-16
// MIT License, Copyright (c) terenceodonoghue (Terence O'Donoghue)
// Waiting for something large, a page or a picture: the sun behind a dark disc, and its light goes around.
//   WaitEclipse { anchors.centerIn: parent; running: page.loading }
// Any size: `width` is the disc, its light reaches as far again on every side. In a row or a button: WaitCells, WaitBars.
import QtQuick

Item {
    id: root

    /// Off, it ends its round and stands
    property bool running: true
    property color ink: Theme.light

    implicitWidth: 92
    implicitHeight: implicitWidth
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    Loop { id: loop; running: root.running; duration: 1.15 * Theme.durLoop }
    ShaderEffect {
        anchors.centerIn: parent
        width: 6 * disc
        height: width
        property real side: width
        property real disc: Math.min(root.width, root.height) / 2
        property real way: loop.way
        property color ink: root.ink
        property color ember: LightFall.ember
        property color ash: LightFall.ash
        property color hole: Theme.surfaceSunken
        fragmentShader: Qt.resolvedUrl("waiteclipse.frag.qsb")
    }
}
