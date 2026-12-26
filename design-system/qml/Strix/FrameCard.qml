// After an effect From Uiverse.io by Tiagoadag - https://uiverse.io/Tiagoadag/cuddly-catfish-6
// MIT License, Copyright (c) Tiagoadag
// A card to be opened: under the pointer or with the keyboard it gives way a little, and the light under it comes out
// all around. It holds whatever stands in it.
//   FrameCard { width: 190; height: 254; onClicked: drive.open(); Label { anchors.centerIn: parent; text: "Drive" } }
// For a group of cards where one is chosen `lit` can be set. A card that only shows something: Card, Surface.
import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    property real radius: Theme.radiusLg
    /// The light is out
    property bool lit: hovered || visualFocus
    /// The second colour of the light: the red of the evening. A quiet one for a mark that stays lit
    property color second: LightFall.ember
    default property alias content: inner.data

    /// How far it has come out: 0 to 1
    property real rise: lit ? 1 : 0
    Behavior on rise { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    /// The width of the frame, and how far the card goes in when it is pressed
    readonly property real gap: rise * (2.5 + (down ? 1.5 : 0))

    implicitWidth: 190
    implicitHeight: 254
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Item {
        ShaderEffect {
            anchors.fill: parent
            anchors.margins: -air
            visible: control.rise > 0
            property size size: Qt.size(control.width, control.height)
            property real air: 44
            property real radius: control.radius
            property real lit: control.rise
            property vector2d fall: Qt.vector2d(LightFall.x, LightFall.y)
            property color ink: Theme.light
            property color ember: control.second
            property color ash: Theme.mix(Theme.surface, control.second, 0.24)
            fragmentShader: Qt.resolvedUrl("framecard.frag.qsb")
        }
        // The card itself; its content goes in with it
        Rectangle {
            anchors.fill: parent
            anchors.margins: control.gap
            radius: control.radius - control.gap
            color: Theme.surfaceRaised
        }
        Lit { radius: control.radius; edge: 1 - control.rise; answers: false }
        FocusRing { target: control; targetRadius: control.radius }
    }
    contentItem: Item {
        id: inner
        scale: 1 - 2 * control.gap / Math.max(1, Math.max(control.width, control.height))
    }
}
