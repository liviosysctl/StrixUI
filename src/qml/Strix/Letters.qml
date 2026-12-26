// Large figures in the light of the sky: bright on the side it comes from, going out on the far side.
// The effect of a layer, for the one large time of the desktop. `at` says where it stands in the picture.
//   Ticker { textStyle: "display"; layer.enabled: true; layer.effect: Letters { at: Qt.point(0.86, 0.86) } }
import QtQuick

ShaderEffect {
    /// Where the figures stand, as shares of the picture
    property point at: Qt.point(0.5, 0.5)
    /// How much light the far side keeps
    property real least: 0.5

    readonly property real dx: Theme.lightAt.x - at.x
    readonly property real dy: Theme.lightAt.y - at.y
    readonly property real far: Math.max(0.01, Math.hypot(dx, dy))
    /// The way to the light, and how fast it goes out along it
    property vector2d way: Qt.vector2d(0.95 * dx / far, 0.75 * dy / far)
    property color ink: Theme.light
    fragmentShader: Qt.resolvedUrl("letters.frag.qsb")
}
