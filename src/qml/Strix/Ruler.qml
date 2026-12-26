// A range as fine strokes. Those of the value are lit, from the light into the colour of the picture where the value
// stands; around the handle they rise.
//   Ruler { width: 300; high: 0.4 }
//   Ruler { width: 300; two: 1; low: 0.3; high: 0.8 }    // from here to there, both ends are handles
//   Ruler { width: 120; still: 1; high: 0.4 }            // only a measure: how full something is
import QtQuick

ShaderEffect {
    id: root
    implicitHeight: 28
    property size size: Qt.size(width, height)
    /// The value, as shares of the width: from `low` to `high`
    property real low: 0
    property real high: 0
    /// 1: `low` is a handle as well
    property real two: 0
    /// 0 at rest to 1 in the hand
    property real swell: 0
    /// 1: a measure without a handle
    property real still: 0
    /// From one stroke to the next, in pixels
    property real pitch: 6
    property color ink: Theme.light
    /// Where the value stands: the colour of the picture, or that of the strokes where they have another one
    property color heart: Qt.colorEqual(ink, Theme.light) ? Theme.accentText : ink
    property color dim: Theme.alpha(Theme.text, 0.17)
    fragmentShader: Qt.resolvedUrl("ruler.frag.qsb")
}
