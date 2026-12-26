// After an effect From Uiverse.io by ElSombrero2 - https://uiverse.io/ElSombrero2/tricky-robin-67
// MIT License, Copyright (c) ElSombrero2 (Rakotondrasoa Nirilala)
// A card with two sides: it turns over under the pointer or with the keyboard. A light runs around its front, on its
// back soft colours float. What stands on both sides is given to it; each lies in an item of the card's size.
//   FlipCard {
//       front: Label { anchors.centerIn: parent; text: "Evening walk" }
//       back: Label { x: Theme.space3; y: Theme.space3; text: "48 pictures" }
//   }
// `turned` can be set, for a card that turns by a press or by itself. What only the back says must also be found
// somewhere else: on a touch screen no pointer rests on it.
import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    property alias front: one.data
    property alias back: two.data
    property bool turned: hovered || visualFocus
    property real radius: Theme.radiusLg
    /// The light around the front, and the colours on the back
    property bool beam: true
    property bool glows: true

    /// 0 the front, 180 the back
    property real angle: turned ? 180 : 0
    Behavior on angle { NumberAnimation { duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }
    readonly property bool over: angle > 90

    implicitWidth: 190
    implicitHeight: 254
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    component Side: Item {
        anchors.fill: parent
        // As it turns the light passes over it
        Rectangle {
            anchors.fill: parent
            z: 1
            radius: control.radius
            color: Theme.light
            opacity: 0.14 * Math.sin(control.angle / 180 * Math.PI)
            visible: opacity > 0.002
        }
    }

    background: Item { FocusRing { target: control; targetRadius: control.radius } }
    contentItem: Item {
        transform: Rotation { origin.x: control.width / 2; origin.y: control.height / 2; axis { x: 0; y: 1; z: 0 } angle: control.angle }
        RectangularShadow {
            anchors.fill: parent
            offset.y: 14
            blur: 40
            radius: control.radius
            color: Qt.rgba(0, 0, 0, 0.6)
        }
        Side {
            visible: !control.over
            Rectangle {
                anchors.fill: parent
                radius: control.radius
                color: Theme.mix(Theme.surface, Theme.surfaceRaised, 0.6)
                Lit { radius: parent.radius; answers: false }
            }
            Item { id: one; anchors.fill: parent }
            Beam { running: control.beam; radius: control.radius; line: 1.5; span: 0.3; glow: 0.7; second: ink }
        }
        Side {
            visible: control.over
            // Its back is drawn the other way round, so it reads right when it has turned
            transform: Scale { origin.x: control.width / 2; xScale: -1 }
            Rectangle { anchors.fill: parent; radius: control.radius; color: Theme.mix(Theme.surface, Theme.surfaceRaised, 0.6); visible: !control.glows }
            ShaderEffect {
                anchors.fill: parent
                visible: control.glows
                property size size: Qt.size(width, height)
                property real radius: control.radius
                property real way: loop.way
                property color ground: Theme.mix(Theme.surface, Theme.surfaceRaised, 0.6)
                property color ink: Theme.light
                property color ember: LightFall.ember
                property color spark: Theme.accent
                fragmentShader: Qt.resolvedUrl("flipcard.frag.qsb")
                Loop { id: loop; running: control.glows && control.over; duration: 1.85 * Theme.durLoop }
            }
            Lit { radius: control.radius; dust: 0; lies: 0; answers: false }
            Item { id: two; anchors.fill: parent }
        }
    }
}
