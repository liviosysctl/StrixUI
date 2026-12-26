// After an effect From Uiverse.io by adamgiebl - https://uiverse.io/adamgiebl/new-bird-34
// MIT License, Copyright (c) adamgiebl (Adam Giebl)
// Button { effect: "arrow" }: the bright plate of its arrow grows over the whole button. iconName puts another symbol
// on it.
import QtQuick

ButtonFace {
    id: face
    tall: Theme.control + Theme.space3
    before: Theme.space5 - Theme.space1
    after: tall + Theme.space3
    radius: Theme.radiusMd + gap

    readonly property int gap: Theme.space1
    readonly property real small: height - 2 * gap
    /// 0 the small plate, 1 the whole button
    property real share: awake ? 1 : 0
    Behavior on share { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    ShaderEffect {
        id: plates
        anchors.fill: parent
        property size size: Qt.size(face.width, face.height)
        property real radius: face.radius
        property real gap: face.gap
        property real wide: face.small + (face.width - 2 * face.gap - face.small) * face.share
        property real press: face.down ? 0.95 : 1
        property color ink: LightFall.glow
        property color ground: Theme.mix(Theme.mix(LightFall.clayFar, LightFall.clayNear, 0.4), Theme.light, 0.11)
        property color hair: Theme.rowLine
        fragmentShader: Qt.resolvedUrl("arrow.frag.qsb")
        Behavior on press { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    }
    // The words, as far as the bright plate has not gone over them
    Item {
        width: face.width - face.gap - plates.wide
        height: parent.height
        clip: true
        Label {
            anchors.verticalCenter: parent.verticalCenter
            x: face.before
            width: face.width - face.before - face.after
            text: face.control.text
            textStyle: "label"
            elide: Text.ElideRight
        }
    }
    Icon {
        x: face.width - face.gap - plates.wide / 2 - width / 2 + 2 * face.share
        anchors.verticalCenter: parent.verticalCenter
        name: face.control.iconName || "arrow-right"
        stroke: 1.6
        color: Theme.inkOnLight
    }
}
