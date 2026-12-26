// After an effect From Uiverse.io by zanina-yassine - https://uiverse.io/zanina-yassine/perfect-penguin-77
// MIT License, Copyright (c) zanina-yassine (Yassine Zanina)
// Button { effect: "foot" }: under the pointer it rises, and along its lower edge a line of light opens. Pressed it
// goes down again and the line burns brighter.
import QtQuick

ButtonFace {
    id: face
    least: 1.5 * Theme.gridCell

    /// 1 under the pointer
    property real up: awake ? 1 : 0
    Behavior on up { NumberAnimation { duration: Theme.durResolve; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    property real push: down ? 1 : 0
    Behavior on push { NumberAnimation { duration: face.down ? Theme.durInstant : Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    readonly property real lift: Theme.reducedMotion ? 0 : up * (1 - 0.7 * push)

    Item {
        width: parent.width
        height: parent.height
        y: -3 * face.lift
        scale: 1 + 0.08 * face.lift
        ShaderEffect {
            anchors.fill: parent
            anchors.margins: -air
            property size size: Qt.size(face.width, face.height)
            property real air: Theme.space5
            property real radius: face.radius
            property real up: face.up + 0.6 * face.push
            property color ink: Theme.light
            property color ground: Theme.mix(LightFall.clayFar, LightFall.clayNear, 0.4)
            property color hair: Theme.rowLine
            fragmentShader: Qt.resolvedUrl("foot.frag.qsb")
        }
        ButtonWords { of: face; ink: Theme.mix(Theme.alpha(Theme.text, 0.7), Theme.text, face.up); sign: face.awake ? Theme.text : Theme.textMuted }
    }
}
