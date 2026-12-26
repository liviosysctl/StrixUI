// After an effect From Uiverse.io by bbaginuk - https://uiverse.io/bbaginuk/quiet-lionfish-18
// MIT License, Copyright (c) bbaginuk
// Runs or holds something: a round key that stands out of its plate. Pressed it goes in, and the other sign jumps up
// in its place. It changes nothing itself:
//   PlayButton { playing: player.playing; onClicked: player.toggle() }
// Another size: width; the sign grows with it.
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    /// It runs, and a press would hold it: two bars, in the light
    property bool playing: false

    text: playing ? "Pause" : "Play"
    implicitWidth: Theme.control + Theme.space5
    implicitHeight: width
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    scale: down ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durInstant } }
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    Accessible.role: Accessible.Button
    Accessible.name: text

    onPlayingChanged: if (!Theme.reducedMotion) jump.restart()

    background: Raised {
        radius: height / 2
        rise: control.down ? -1 : 1
        over: control.hovered || control.visualFocus ? 1 : 0
        Behavior on rise { NumberAnimation { duration: control.down ? Theme.durFast : Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on over { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        FocusRing { target: control; targetRadius: parent.radius }
    }
    contentItem: Item {
        Shape {
            id: sign
            // A triangle looks as if it stood too far to the left
            x: (parent.width - width) / 2 + (control.playing ? 0 : 0.02 * parent.width)
            y: (parent.height - height) / 2
            width: 24
            height: 24
            scale: size * grown
            preferredRendererType: Shape.CurveRenderer
            readonly property real size: control.width / 62
            property real grown: 1
            ShapePath {
                fillColor: control.playing ? Theme.accentText : Theme.text
                strokeColor: fillColor
                strokeWidth: 1
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: Icons.path(control.playing ? "pause" : "play") }
            }
        }
    }
    ParallelAnimation {
        id: jump
        SequentialAnimation {
            NumberAnimation { target: sign; property: "grown"; from: 0; to: 1.18; duration: Theme.durFast; easing.type: Easing.OutQuad }
            NumberAnimation { target: sign; property: "grown"; to: 1; duration: Theme.durFast; easing.type: Easing.InOutQuad }
        }
        NumberAnimation { target: sign; property: "opacity"; from: 0; to: 1; duration: Theme.durFast }
    }
}
