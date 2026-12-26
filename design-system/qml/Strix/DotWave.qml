// A cloth of fine dots in the light of the hour, for the ground of a card. It hangs still, and waves as long as
// `waving` says so: while the pointer is on the card, or while something runs. Then it runs out and settles.
//   Item { HoverHandler { id: over }
//          DotWave { anchors.fill: parent; radius: Theme.radiusLg; waving: over.hovered } }
// It lies under what the card says, its bright side at the right. It takes no presses.
import QtQuick

ShaderEffect {
    id: root

    property bool waving: false
    /// The corners of the card it fills
    property real radius: 0

    implicitWidth: 220
    implicitHeight: 240

    property size size: Qt.size(width, height)
    /// On a larger card there are more dots, not larger gaps
    property size count: Qt.size(Math.max(2, Math.round(width / 4.8)), Math.max(2, Math.min(80, Math.round(height * 0.62 / 5.2))))
    /// Comes back to itself after ten pi
    property real wave: 2.9
    property real swing: Math.min(Theme.space6, height * 0.1)
    property real power: Theme.lightPower
    property color ink: Theme.light
    fragmentShader: Qt.resolvedUrl("dotwave.frag.qsb")

    readonly property bool runs: waving && visible && !Theme.reducedMotion
    readonly property real whole: 10 * Math.PI
    /// How far it comes in a millisecond
    readonly property real pace: whole / 24000
    /// Where it may settle: here most of its crests lie in the light, elsewhere it could stand as good as empty
    readonly property var rests: [2.9, 9.7, 16.6, 21.7, 27.5]

    onRunsChanged: {
        out.stop()
        roll.stop()
        wave %= root.whole
        if (runs) { roll.from = wave; roll.to = wave + root.whole; roll.start(); return }
        const rest = rests.find(r => r > wave + 0.5) || rests[0] + root.whole
        if (Theme.reducedMotion || !visible) { wave = rest; return }
        out.to = rest
        // It leaves at the pace it has and comes to stand
        out.duration = 2 * (rest - wave) / pace
        out.start()
    }
    NumberAnimation { id: roll; target: root; property: "wave"; duration: 24000; loops: Animation.Infinite }
    NumberAnimation { id: out; target: root; property: "wave"; easing.type: Easing.OutQuad }
}
