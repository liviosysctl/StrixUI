// After an effect From Uiverse.io by TimTrayler - https://uiverse.io/TimTrayler/big-crab-49
// MIT License, Copyright (c) TimTrayler (Tim Trayler)
// The plate of something that can be touched: it stands out of the plate it lies on, and its shadow falls away from
// the sun or the moon of the picture (LightFall). The same drawing lies flat or is pressed in.
//   Raised { radius: height / 2; over: button.hovered ? 1 : 0; hot: button.down ? 1 : 0 }
//   Raised { rise: -1; air: 0 }                  // a groove
// Whoever uses it moves these numbers; it moves nothing itself. Its shadow is drawn beyond its size.
import QtQuick

Item {
    id: root

    property real radius: Theme.radiusMd
    /// 1 stands out, 0 lies flat, -1 is pressed in
    property real rise: 1
    /// 0 to 1: it stands out further
    property real over: 0
    /// 0 to 1: the plate itself is light, and shines on what is around it
    property real hot: 0
    /// How much light gathers along the inside of its edge
    property real inner: 0
    /// Its colour, where it looks at the light and where it does not
    property color near: LightFall.clayNear
    property color far: LightFall.clayFar
    property color ink: Theme.light
    /// The line around it while it does not stand out
    property color hair: Theme.rowLine
    /// The room for its shadows; none is needed where it is only pressed in
    property real air: Theme.space7

    ShaderEffect {
        anchors.fill: parent
        anchors.margins: -root.air
        property size size: Qt.size(root.width, root.height)
        property real air: root.air
        property real radius: root.radius
        property real rise: root.rise
        property real over: root.over
        property real hot: root.hot
        property real inner: root.inner
        property vector2d fall: Qt.vector2d(LightFall.x, LightFall.y)
        property color ink: root.ink
        property color near: root.near
        property color far: root.far
        property color hair: root.hair
        fragmentShader: Qt.resolvedUrl("raised.frag.qsb")
    }
}
