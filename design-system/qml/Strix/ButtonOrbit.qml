// After an effect From Uiverse.io by gharsh11032000 - https://uiverse.io/gharsh11032000/cuddly-turkey-5
// MIT License, Copyright (c) gharsh11032000 (Harsh Gupta)
// Button { effect: "orbit" }: a frame of light behind the button. Under the pointer it swings half around, and its
// shine with it; pressed it goes behind the button.
import QtQuick

ButtonFace {
    id: face
    least: 1.5 * Theme.gridCell

    ShaderEffect {
        anchors.fill: parent
        anchors.margins: -air
        property size size: Qt.size(face.width, face.height)
        property real air: Math.max(Theme.space8, face.width / 2)
        property real radius: face.radius
        property real turn: face.awake ? -Math.PI : 0
        property real over: face.awake ? 1 : 0
        property real full: face.down ? 0.75 : 1
        property color ink: Theme.light
        property color ember: LightFall.ember
        property color dark: Theme.mix(Theme.surface, Theme.text, 0.13)
        property color ground: Theme.mix(Theme.surface, Theme.surfaceSunken, 0.5)
        fragmentShader: Qt.resolvedUrl("orbit.frag.qsb")
        Behavior on turn { NumberAnimation { duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
        Behavior on over { NumberAnimation { duration: Theme.durSlow } }
        Behavior on full { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: face.down ? Theme.easeOut : Theme.easeSpring } }
    }
    ButtonWords { of: face }
}
