// After an effect From Uiverse.io by adamgiebl - https://uiverse.io/adamgiebl/serious-penguin-95
// MIT License, Copyright (c) adamgiebl (Adam Giebl)
// A surface sunk into the plate, the counterpart of what is raised: a display, a place something is put into, a
// field. Its shadow falls from the side where the sun or the moon stands.
//   Well { width: 220; height: 176; Label { anchors.centerIn: parent; text: "23:10"; textStyle: "emblem" } }
//   Well { height: Theme.control; radius: Theme.radiusMd }      // flat, its shadow is as much smaller
import QtQuick

Item {
    id: root

    property real radius: Math.min(30, height / 2)
    /// How deep it lies; by itself as deep as its size bears
    property real depth: Math.max(0.2, Math.min(1, Math.min(width, height) / 176))
    property color ground: Theme.mix(Theme.surfaceSunken, Theme.surfaceRaised, 0.35)
    default property alias content: inner.data

    implicitWidth: 220
    implicitHeight: 176

    ShaderEffect {
        anchors.fill: parent
        property size size: Qt.size(width, height)
        property real radius: Math.min(root.radius, width / 2, height / 2)
        property real deep: root.depth
        property real power: Theme.lightPower
        property vector2d fall: Qt.vector2d(LightFall.x, LightFall.y)
        property color ground: root.ground
        property color ink: Theme.light
        property color word: Theme.text
        fragmentShader: Qt.resolvedUrl("well.frag.qsb")
    }
    Item { id: inner; anchors.fill: parent }
}
