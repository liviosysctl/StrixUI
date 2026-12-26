// After an effect From Uiverse.io by Navarog21 - https://uiverse.io/Navarog21/loud-bird-67
// MIT License, Copyright (c) Navarog21 (Arkiweez)
// Button { effect: "brackets" }: it stands between two brackets. Under the pointer they close to a frame, and light
// gathers in it, more of it while it is pressed.
import QtQuick

ButtonFace {
    id: face
    tall: Theme.control + Theme.space4
    least: 3 * Theme.space7
    textStyle: "heading"
    scale: down ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: face.down ? Theme.durInstant : Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    ShaderEffect {
        anchors.fill: parent
        property size size: Qt.size(face.width, face.height)
        property real radius: face.radius
        /// 0 two brackets, 1 a frame
        property real shut: face.awake ? 1 : 0
        property real arm: 15 + (size.width / 2 + 1 - 15) * shut
        property real gather: face.awake ? 0.42 : 0
        property real push: face.down ? 0.3 : 0
        property real inner: gather + push
        property color ink: Theme.light
        fragmentShader: Qt.resolvedUrl("brackets.frag.qsb")
        Behavior on shut { NumberAnimation { duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }
        Behavior on gather { NumberAnimation { duration: Theme.durResolve; easing.type: Easing.InOutQuad } }
        Behavior on push { NumberAnimation { duration: face.down ? Theme.durInstant : Theme.durSlow } }
    }
    ButtonWords { of: face }
}
