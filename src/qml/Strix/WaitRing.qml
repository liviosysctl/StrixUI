// After an effect From Uiverse.io by xXJollyHAKERXx - https://uiverse.io/xXJollyHAKERXx/lucky-falcon-75
// MIT License, Copyright (c) xXJollyHAKERXx
// Waiting, quieter than WaitEclipse: a thin ring in which light and glow go around.
//   WaitRing { anchors.centerIn: parent; running: search.busy }
// Any size: `width` is the ring, a little of its light lies outside. Something may stand in its middle.
import QtQuick

Item {
    id: root

    /// Off, it ends its round and stands
    property bool running: true
    property color ink: Theme.light
    /// What lies in it: the colour of the plate it stands on
    property color hole: Theme.surface

    implicitWidth: 104
    implicitHeight: implicitWidth
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    Loop { id: loop; running: root.running; duration: 1.2 * Theme.durLoop }
    ShaderEffect {
        anchors.centerIn: parent
        width: 3.6 * disc
        height: width
        property real side: width
        property real disc: Math.min(root.width, root.height) / 2
        property real way: loop.way
        property color ink: root.ink
        property color ember: LightFall.ember
        property color hole: root.hole
        fragmentShader: Qt.resolvedUrl("waitring.frag.qsb")
    }
}
