// Counts side by side as bars: the one under the pointer or the keys is lit, and the readout over it says what it is.
// When the pointer or the keyboard leaves, it goes back to the newest one.
//   Bars { values: [0, 40, 68, 80]; figure: n => n + " commits"; words: i => dates[i] }
// Keys: Left and Right, Home and End. For work per week in a row of a list: WeekRuler.
import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T

T.Control {
    id: root

    /// Oldest first, from nought on
    property var values: []
    property var figure: value => String(value)
    property var words: index => ""
    /// The top of the scale; 0 fits the highest value
    property real high: 0

    readonly property int newest: values.length - 1
    /// The bar the readout is on, -1 for the newest
    property int picked: -1
    readonly property int at: picked < 0 ? newest : Math.min(picked, newest)
    readonly property real most: high > 0 ? high : Math.max(1e-9, ...values)

    readonly property real gap: Math.max(Theme.space1, Math.min(Theme.space3, width / Math.max(1, values.length) * 0.23))
    readonly property real step: (width + gap) / Math.max(1, values.length)

    implicitWidth: 336
    implicitHeight: 158
    focusPolicy: Qt.StrongFocus
    Keys.onPressed: event => {
        const to = ({ [Qt.Key_Left]: at - 1, [Qt.Key_Right]: at + 1, [Qt.Key_Home]: 0, [Qt.Key_End]: newest })[event.key]
        event.accepted = to !== undefined
        if (event.accepted) picked = Math.max(0, Math.min(newest, to))
    }
    // Without the keys and the pointer it goes back to the newest one
    onActiveFocusChanged: if (!activeFocus) picked = -1

    Accessible.role: Accessible.Chart
    Accessible.name: newest >= 0 ? figure(values[at]) + ", " + words(at) : ""

    contentItem: Item {
        Repeater {
            model: root.values.length
            Item {
                id: bar
                required property int index
                readonly property bool lit: index === root.at
                x: index * root.step
                width: root.step - root.gap
                height: root.height

                RectangularShadow {
                    anchors.fill: body
                    visible: opacity > 0
                    opacity: bar.lit ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                    radius: body.radius
                    blur: Theme.space5
                    color: Theme.alpha(Theme.accent, 0.55)
                }
                Rectangle {
                    id: body
                    anchors.bottom: parent.bottom
                    width: parent.width
                    // The readout stands over the highest one
                    height: Math.max(5, (root.values[bar.index] || 0) / root.most * (root.height - readout.height - Theme.space1))
                    Behavior on height { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                    radius: Math.min(Theme.radiusSm, width / 2, height / 2)
                    gradient: Gradient {
                        GradientStop { position: 0; color: bar.lit ? LightFall.glow : Theme.alpha(Theme.text, 0.24); Behavior on color { ColorAnimation { duration: Theme.durFast } } }
                        GradientStop { position: 1; color: bar.lit ? Theme.alpha(Theme.accentText, 0.6) : Theme.alpha(Theme.text, 0.08); Behavior on color { ColorAnimation { duration: Theme.durFast } } }
                    }
                }
            }
        }
        Readout {
            id: readout
            visible: root.newest >= 0
            x: Math.max(-Theme.space2, Math.min(root.width - width + Theme.space2, root.at * root.step + (root.step - root.gap - width) / 2))
            Behavior on x { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }
            text: root.newest >= 0 ? root.figure(root.values[root.at]) : ""
            note: root.newest >= 0 ? root.words(root.at) : ""
        }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            function read() { root.picked = Math.max(0, Math.min(root.newest, Math.floor((mouseX + root.gap / 2) / root.step))) }
            onPositionChanged: read()
            onEntered: read()
            onPressed: { root.forceActiveFocus(Qt.MouseFocusReason); read() }
            onExited: root.picked = -1
        }
    }

    background: Item { FocusRing { target: root } }
}
