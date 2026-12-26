// After an effect From Uiverse.io by mobinkakei - https://uiverse.io/mobinkakei/loud-parrot-63
// MIT License, Copyright (c) mobinkakei (Mobeen)
// A pattern of hollow cubes for an area where nothing stands: the lower end of a page, the back of something. Which
// side of them is bright says the sun or the moon of the picture.
//   Cubes { anchors.fill: parent }
//   Cubes { opacity: 0.3; unit: 3; fade: 0 }     // quieter, smaller and to its upper edge
// It stands still. Text does not go on it.
import QtQuick

ShaderEffect {
    id: root

    /// The scale: a cube is about 17 by 13 of it
    property real unit: 5
    /// The share of the height in which it comes up from nothing
    property real fade: 0.3
    /// Where it lies in the corners of a plate, their radius
    property real radius: 0

    implicitWidth: 380
    implicitHeight: 200
    Accessible.ignored: true

    property size size: Qt.size(width, height)
    property color lid: Theme.mix(Theme.surface, Theme.light, 0.34 - 0.44 * LightFall.y)
    property color west: Theme.mix(Theme.surface, Theme.light, 0.04 + 0.34 * Math.max(0, -LightFall.x))
    property color east: Theme.mix(Theme.surface, Theme.light, 0.04 + 0.34 * Math.max(0, LightFall.x))
    fragmentShader: Qt.resolvedUrl("cubes.frag.qsb")
}
