// A small moon that says how far something is: new for off, full for on, and everything between.
//   Phase { width: 20; full: control.checked ? 1 : 0 }
import QtQuick

Item {
    id: root

    /// 0 new, 1 full
    property real full: 0
    property color ink: Theme.light
    property color ring: Theme.alpha(Theme.text, 0.5)
    /// How strong its light around it is
    property real glow: 1
    /// From where it is lit, as an angle: from the left without one
    property real lean: Math.PI + 0.45

    implicitWidth: 18
    implicitHeight: implicitWidth
    ShaderEffect {
        anchors.centerIn: parent
        width: root.width + 2 * air
        height: width
        property real side: width
        property real air: Math.max(5, root.width * 0.55)
        property real full: root.full
        property real glow: root.glow
        property real lean: root.lean
        property color ink: root.ink
        property color ring: root.ring
        fragmentShader: Qt.resolvedUrl("phase.frag.qsb")
    }
}
