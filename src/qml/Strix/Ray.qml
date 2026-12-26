// A stroke of light with round ends that shines on what is around it: the bar of a switch, the line under a field.
// Its size is that of the stroke; the shine goes beyond it.
//   Ray { width: 3; height: 22; glow: 0.5 }
import QtQuick

Item {
    id: root

    property color ink: Theme.accentText
    /// How strong it shines, and how far
    property real glow: 0.5
    property real air: Theme.space4

    ShaderEffect {
        anchors.fill: parent
        anchors.margins: -root.air
        visible: root.width > 0 && root.height > 0
        property size size: Qt.size(root.width, root.height)
        property real air: root.air
        property real glow: root.glow
        property color ink: root.ink
        fragmentShader: Qt.resolvedUrl("ray.frag.qsb")
    }
}
