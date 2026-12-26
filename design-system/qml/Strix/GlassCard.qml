// After an effect From Uiverse.io by monkey_8812 - https://uiverse.io/monkey_8812/curly-moth-56
// MIT License, Copyright (c) monkey_8812 (Monkey Z)
// A card of frosted glass with a light that turns behind it, for one thing among others that is alive: the weather,
// what plays. What stands in it lies on a pane, `beside` holds what lies next to that.
//   GlassCard {
//       Label { text: "Weather"; textStyle: "title" }
//       beside: IconButton { anchors { right: parent.right; bottom: parent.bottom } iconName: "chevron-right" }
//   }
// Nothing is blurred live, so it costs no more than a gradient. Once on a page.
import QtQuick

Item {
    id: root

    /// Off, the light behind it ends its turn and stands
    property bool running: true
    property real radius: Theme.radiusLg
    /// How much of the width the pane takes; 0 for none, then the content lies on the whole card
    property real pane: 0.62
    property color ink: Theme.light
    property color second: LightFall.ember
    default property alias content: inner.data
    property alias beside: rest.data

    readonly property real inset: Theme.space2

    implicitWidth: 190
    implicitHeight: 254

    Loop { id: loop; running: root.running; duration: 8 * Theme.durLoop }
    ShaderEffect {
        anchors.fill: parent
        property size size: Qt.size(width, height)
        property real radius: root.radius
        property real disc: 0.34 * Math.min(root.width, 0.75 * root.height)
        property real way: loop.way
        property real inner: root.radius - root.inset
        property vector4d pane: Qt.vector4d(root.inset, root.inset, root.pane > 0 ? root.width * root.pane - root.inset : 0, root.height - 2 * root.inset)
        property color ink: root.ink
        property color ember: root.second
        property color ground: Theme.surface
        property color word: Theme.text
        fragmentShader: Qt.resolvedUrl("glasscard.frag.qsb")
    }
    Item {
        id: rest
        anchors { fill: parent; margins: root.inset; leftMargin: root.pane > 0 ? root.width * root.pane + root.inset : root.inset }
    }
    Item {
        id: inner
        anchors { fill: parent; margins: root.inset + Theme.space3; rightMargin: root.pane > 0 ? root.width * (1 - root.pane) + Theme.space2 : root.inset + Theme.space3 }
    }
}
