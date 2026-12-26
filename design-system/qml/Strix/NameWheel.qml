// After an effect From Uiverse.io by byllzz - https://uiverse.io/byllzz/little-wombat-0
// MIT License, Copyright (c) byllzz (Bilal Malik)
// A wheel of names in large letters: the one at the light is chosen, the others stand blurred over and under it. A
// press goes on to the next one, the wheel of the mouse and Up and Down turn it either way.
//   NameWheel { names: ["Battersea", "Venice", "Limehouse"]; at: 1; onTurned: index => Theme.show("nocturne", plates[index]) }
// For a few names that are nice to turn through. Where one looks for something, a Select is quicker.
import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T

T.Control {
    id: root

    property var names: []
    /// Which one is chosen
    property int at: 0
    readonly property string text: names[at] || ""
    /// What the wheel is for, for a screen reader
    property string name
    /// The person turned it
    signal turned(int index)

    function turn(to) {
        const next = Math.max(0, Math.min(names.length - 1, to))
        if (next === at) return
        at = next
        turned(next)
    }

    /// From one name to the next, in degrees
    readonly property int pitch: 28
    /// Where the wheel stands, in names
    property real place: at
    Behavior on place { NumberAnimation { duration: Theme.durReveal; easing.type: Easing.OutExpo } }

    implicitWidth: 2.5 * Theme.gridCell
    implicitHeight: 6 * Theme.control
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled

    Accessible.role: Accessible.SpinBox
    Accessible.name: name
    Accessible.description: text

    Keys.onPressed: event => {
        const to = ({ [Qt.Key_Down]: at + 1, [Qt.Key_Up]: at - 1, [Qt.Key_Home]: 0, [Qt.Key_End]: names.length - 1, [Qt.Key_Space]: (at + 1) % names.length })[event.key]
        event.accepted = to !== undefined
        if (event.accepted) turn(to)
    }
    TapHandler { onTapped: { root.forceActiveFocus(Qt.MouseFocusReason); root.turn((root.at + 1) % root.names.length) } }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    // One notch, one name. A touchpad sends parts of one: they are added up
    WheelHandler {
        property real rest: 0
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            rest -= event.angleDelta.y / 120
            const by = Math.trunc(rest)
            if (!by) return
            rest -= by
            root.turn(root.at + by)
        }
    }

    background: Item {
        ShaderEffect {
            anchors.fill: parent
            anchors.margins: -air
            property size size: Qt.size(root.width, root.height)
            property real air: Theme.space7
            property real radius: Theme.radiusLg + Theme.space2
            property real turn: -root.place * root.pitch * Math.PI / 180
            property vector2d hub: Qt.vector2d(root.width / 2 + 3, 0)
            property real rim: 155
            property vector2d fall: Qt.vector2d(LightFall.x, LightFall.y)
            property color ink: Theme.accentText
            property color ground: Theme.surface
            property color tooth: LightFall.clayNear
            property color hair: Theme.rowLine
            fragmentShader: Qt.resolvedUrl("wheel.frag.qsb")
        }
        FocusRing { target: root; targetRadius: Theme.radiusLg + Theme.space2 }
    }
    contentItem: Item {
        clip: true
        Ray {
            x: Theme.space3 + 2
            anchors.verticalCenter: parent.verticalCenter
            width: 7
            height: 7
            glow: 0.45
        }
        Repeater {
            model: root.names
            Label {
                id: word
                required property int index
                required property string modelData
                /// How far it stands from the light, in names
                readonly property real away: index - root.place
                readonly property real dim: Math.min(1, Math.abs(away))
                x: 38
                anchors.verticalCenter: parent.verticalCenter
                visible: Math.abs(away) < 3
                text: modelData
                textStyle: "title-lg"
                opacity: 1 - 0.86 * dim
                transform: Rotation { origin.x: 280; origin.y: word.height / 2; angle: word.away * root.pitch }
                layer.enabled: visible
                layer.smooth: true
                layer.effect: MultiEffect {
                    // The chosen one shines, the others are out of focus
                    autoPaddingEnabled: true
                    blurEnabled: word.dim > 0.02
                    blurMax: 24
                    blur: 0.17 * word.dim
                    shadowEnabled: word.dim < 0.98
                    shadowColor: Theme.alpha(Theme.accentText, 0.4 * (1 - word.dim))
                    shadowBlur: 1
                }
            }
        }
    }
}
