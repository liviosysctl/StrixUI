// After an effect From Uiverse.io by aryamitra06 - https://uiverse.io/aryamitra06/silent-lion-21
// MIT License, Copyright (c) aryamitra06 (Aryamitra Chaudhuri)
// Waiting in a small place, as strokes of a ruler that rise one after the other: in a button, in a row, beside a word.
//   WaitBars { width: Theme.icon; height: Theme.icon }
//   WaitBars { ink: Theme.inkOnLight }       // on a primary button
// `height` is what the middle stroke reaches when it is highest; its light goes a little further.
import QtQuick
import QtQuick.Window

Item {
    id: root

    /// Off, it ends its round and stands
    property bool running: true
    property color ink: Theme.light

    implicitWidth: 40
    implicitHeight: 60
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    Loop { id: loop; running: root.running; duration: 0.75 * Theme.durLoop }
    ShaderEffect {
        // Worked out in the pixels of the screen: the strokes lie on whole ones
        readonly property real dots: Math.max(1, Screen.devicePixelRatio)
        readonly property real step: Math.max(2, Math.floor(Math.min((root.width * dots + 0.4) / 4.4, root.height * dots / 6)))
        readonly property real reach: Math.min(5 * dots, 0.8 * step)
        readonly property real air: Math.ceil(3 * reach)
        x: Math.round((root.width * dots - size.width) / 2) / dots
        y: (root.height - height) / 2
        width: size.width / dots
        height: size.height / dots
        property size size: Qt.size(4 * step + wide + 2 * air, root.height * dots + 2 * air)
        property real wide: Math.max(1, Math.round(step * 0.36))
        property real pitch: step
        property real high: root.height * dots / 1.5
        property real glow: reach
        property real shine: root.ink.hslLightness > 0.4 ? 1 : 0
        property real way: loop.way
        property color ink: root.ink
        fragmentShader: Qt.resolvedUrl("waitbars.frag.qsb")
    }
}
