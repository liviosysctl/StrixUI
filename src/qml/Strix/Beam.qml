// After an effect From Uiverse.io by bhaveshxrawat - https://uiverse.io/bhaveshxrawat/dangerous-quail-58
// MIT License, Copyright (c) bhaveshxrawat (Bhavesh Rawat)
// Something is at work here: two lights run around the edge of a card, a row or a field while it lasts. Laid over
// it, it takes its size and nothing else, and what lies under it can still be pressed.
//   Surface { id: card; Beam { running: copy.runs; radius: card.radius } }
//   Beam { running: timer.runs; at: timer.seconds / 60 }        // around once a minute, a step with every second
// How far something is, it does not say: that is ProgressBar or a figure in the card.
import QtQuick

Item {
    id: root

    /// Off, the lights go out
    property bool running: true
    property real radius: Theme.radiusLg
    property real line: Theme.lineBold
    /// Where the lights are, 0 to 1, when they are to follow something. Below 0 they run by themselves. For what runs
    /// for long in sight: it is drawn only when this changes
    property real at: -1
    /// How long one light is, as a share of the way around
    property real span: 0.16
    /// How much light falls beside the line, 0 for none
    property real glow: 1
    property color ink: Theme.light
    /// The other light; the same as `ink` for two of one kind
    property color second: LightFall.ember

    anchors.fill: parent
    opacity: running ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    Accessible.role: Accessible.Animation
    Accessible.name: "Running"

    Loop { id: loop; running: root.running && root.at < 0; duration: 2.2 * Theme.durLoop }
    ShaderEffect {
        anchors.fill: parent
        anchors.margins: -air
        property size size: Qt.size(root.width, root.height)
        property real air: 16
        property real radius: root.radius
        property real line: root.line
        property real span: root.span
        property real way: root.at < 0 ? loop.way : root.at
        property real glow: root.glow
        property color ink: root.ink
        property color ember: root.second
        fragmentShader: Qt.resolvedUrl("beam.frag.qsb")
    }
}
