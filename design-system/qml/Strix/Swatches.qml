// After an effect From Uiverse.io by Cobp - https://uiverse.io/Cobp/horrible-quail-18
// MIT License, Copyright (c) Cobp (Fabio Cobb)
// Colours in a row, close to one another. The one under the pointer grows and says its name, and its neighbours grow
// with it. What a press does is the caller's business; `done` is what it then says for a moment:
//   Swatches { colors: [{ name: "Nocturne", color: "#c39a5c" }, …]; done: "Copied"; onPicked: index => copy(colors[index].color) }
// Left and Right walk along the row, Return and Space press. Leave space-6 free over it for the name.
import QtQuick
import QtQuick.Templates as T

T.Control {
    id: root

    /// { name, color } each
    property var colors: []
    /// What the name turns into after a press; without it the name stays
    property string done
    /// A colour was pressed
    signal picked(int index)

    /// The one under the pointer, or under the keyboard; -1 without one
    readonly property int at: hover.hovered ? Math.max(0, Math.min(colors.length - 1, Math.floor((hover.point.position.x - leftPadding) / pitch))) : visualFocus ? keyed : -1
    property int keyed: 0
    property bool said: false
    onAtChanged: said = false

    readonly property int pitch: 30
    readonly property int tall: Theme.control + Theme.space1 + 2
    /// How much each one lies under its neighbours
    readonly property int lap: Theme.space1

    function press(index) {
        if (index < 0) return
        keyed = index
        picked(index)
        if (done) { said = true; rest.restart() }
    }
    Timer { id: rest; interval: 1300; onTriggered: root.said = false }

    leftPadding: lap
    rightPadding: lap
    implicitWidth: colors.length * pitch + 2 * lap
    implicitHeight: tall
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled

    Accessible.role: Accessible.List
    Accessible.name: "Colours"
    Accessible.description: at < 0 ? "" : colors[at].name

    Keys.onPressed: event => {
        const to = ({ [Qt.Key_Left]: keyed - 1, [Qt.Key_Right]: keyed + 1, [Qt.Key_Home]: 0, [Qt.Key_End]: colors.length - 1 })[event.key]
        const go = [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)
        event.accepted = to !== undefined || go
        if (go) press(keyed)
        else if (event.accepted) keyed = Math.max(0, Math.min(colors.length - 1, to))
    }
    // Which one is meant is asked of the row and not of the single colours, which lie over one another as they grow.
    // Grown they stand out over the row, so it reaches a little further while the pointer is on it
    HoverHandler { id: hover; margin: hovered ? Theme.space3 : 0; cursorShape: Qt.PointingHandCursor }
    TapHandler { id: tap; margin: Theme.space3; onTapped: root.press(root.at) }

    contentItem: Item {
        Repeater {
            model: root.colors
            Item {
                id: swatch
                required property int index
                required property var modelData
                readonly property int away: root.at < 0 ? 9 : Math.abs(index - root.at)
                x: index * root.pitch - root.lap
                width: root.pitch + 2 * root.lap
                height: root.height
                z: 9 - away
                scale: Theme.reducedMotion ? (away ? 1 : 1.15) : [1.5, 1.3, 1.15][away] || 1
                Behavior on scale { NumberAnimation { duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
                Raised {
                    readonly property color ink1: swatch.modelData.color
                    anchors.fill: parent
                    air: 0
                    rise: 0
                    radius: Theme.radiusSm + 1
                    near: Theme.mix(ink1, Theme.light, 0.1)
                    far: Theme.mix(ink1, Theme.surfaceSunken, 0.3)
                    hair: Theme.alpha(Theme.light, 0.16)
                    scale: tap.pressed && swatch.away === 0 ? 0.92 : 1
                    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                }
            }
        }
        // The ring goes around the one the keyboard is on
        Item {
            x: tip.middle - width / 2
            y: (root.tall - height) / 2
            z: 11
            width: 1.5 * (root.pitch + 2 * root.lap)
            height: 1.5 * root.tall
            FocusRing { target: root; targetRadius: 1.5 * Theme.radiusSm }
        }
        // Its name, over the one it belongs to; it glides along with the pointer
        Rectangle {
            id: tip
            readonly property bool on: root.at >= 0
            property int last: 0
            Connections { target: root; function onAtChanged() { if (root.at >= 0) tip.last = root.at } }
            property real middle: (last + 0.5) * root.pitch
            Behavior on middle { enabled: tip.opacity > 0; NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            z: 10
            x: middle - width / 2
            y: -0.25 * root.tall - height - Theme.space2 + (on ? 0 : Theme.space2)
            width: word.implicitWidth + 2 * Theme.space2 + 2
            height: word.implicitHeight + 3
            radius: Theme.radiusSm + 1
            color: Theme.light
            opacity: on ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
            Behavior on y { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Label {
                id: word
                anchors.centerIn: parent
                text: root.said ? root.done : (root.colors[tip.last] || { name: "" }).name
                textStyle: "caption"
                font.weight: Font.Medium
                color: Theme.inkOnLight
            }
        }
    }
}
