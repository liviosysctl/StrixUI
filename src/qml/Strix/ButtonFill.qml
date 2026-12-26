// After an effect From Uiverse.io by xueyuantan - https://uiverse.io/xueyuantan/rotten-pig-19
// MIT License, Copyright (c) xueyuantan (????)
// Button { effect: "fill" }: light runs into it from the left, and its words turn dark where it has come to. It stands
// out of its plate (Raised).
import QtQuick

ButtonFace {
    id: face
    least: 4 * Theme.control
    radius: height / 2
    scale: down ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: face.down ? Theme.durInstant : Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    /// How far the light has come
    property real share: awake ? 1 : 0
    Behavior on share { NumberAnimation { duration: Theme.durFlip; easing.type: Easing.OutQuad } }

    Raised { anchors.fill: parent; radius: face.radius; over: 0.5 * face.share }
    ButtonWords { of: face }
    ShaderEffect {
        anchors.fill: parent
        visible: face.share > 0
        property size size: Qt.size(face.width, face.height)
        property real radius: face.radius
        property real share: face.share
        property color ink: Theme.light
        property color ember: LightFall.ember
        fragmentShader: Qt.resolvedUrl("fill.frag.qsb")
    }
    // The same words once more, dark, as far as the light has come
    Item {
        width: parent.width * face.share
        height: parent.height
        clip: true
        visible: face.share > 0
        Item {
            width: face.width
            height: face.height
            ButtonWords { of: face; ink: Theme.inkOnLight }
        }
    }
}
