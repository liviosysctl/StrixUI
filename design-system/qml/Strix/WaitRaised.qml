// After an effect From Uiverse.io by gogo_3618 - https://uiverse.io/gogo_3618/slimy-gecko-94
// MIT License, Copyright (c) gogo_3618 (HACKER)
// Waiting, as a thing one could touch: a ring that stands out of its plate, with the shadow of the hour, and light
// that goes around in its groove.
//   WaitRaised { anchors.centerIn: parent; running: backup.runs }
//   WaitRaised { width: 40; plate: false }       // small, only the ring
import QtQuick

Item {
    id: root

    /// Off, it ends its round and stands
    property bool running: true
    property color ink: Theme.light
    /// The plate under the ring; without it the ring fills the size
    property bool plate: true

    implicitWidth: 146
    implicitHeight: implicitWidth
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    Loop { id: loop; running: root.running; duration: 1.45 * Theme.durLoop }
    ShaderEffect {
        anchors.centerIn: parent
        // Room for the shadow
        width: ((root.plate ? 146 : 96) + 80) * unit
        height: width
        property real side: width
        property real unit: Math.min(root.width, root.height) / (root.plate ? 146 : 96)
        property real way: loop.way
        property real tile: root.plate ? 1 : 0
        property vector2d fall: Qt.vector2d(LightFall.x, LightFall.y)
        property color ink: root.ink
        property color ember: LightFall.ember
        property color near: LightFall.clayNear
        property color far: LightFall.clayFar
        property color groove: Theme.mix(Theme.surface, Theme.text, 0.045)
        fragmentShader: Qt.resolvedUrl("waitraised.frag.qsb")
    }
}
