// Values that come live, as a curve that glows in the colour of the picture and wanders to the left without a jerk. A
// second one runs quietly behind it in the partner of that colour (Theme.second), a stroke under it stands for every
// value, every tenth is longer. The readout stands on the newest value; it follows the pointer or the keys to any other
// one, and the curve waits as long as one reads.
//   GlowLine { values: Traffic.downs; quiet: Traffic.ups; tick: Traffic.count; beat: 1000
//              least: 2e6; bend: 0.36; figure: v => Bytes.rate(v) }
// `values` has the newest one last; NaN where there was none. `tick` counts them: it goes up by one with every new
// value, so the curve knows how far it has to go. Without it the curve stands still.
// Keys: Left and Right, Home and End, Escape. The readout may stand out of the item, above it and at the right, so
// nothing around it may clip. For a few values that stand: LineChart.
import QtQuick
import QtQuick.Window
import QtQuick.Templates as T

T.Control {
    id: root

    property var values: []
    /// The curve behind it, as long as `values`
    property var quiet: []
    /// The number of the newest value
    property real tick: values.length - 1
    /// How long from one value to the next, in ms
    property int beat: 1000
    /// How many values are in view, up to 45
    property int span: 40
    /// The scale. A high of 0 fits the highest value in view, but not below `least`
    property real low: 0
    property real high: 0
    property real least: 1
    /// Below 1 it lifts what is small, so a trickle still shows beside a flood
    property real bend: 1
    /// How a value is written, and how long ago it was
    property var figure: value => String(value)
    property var words: ago => ago < 1 ? "now" : ago + " s ago"
    /// Off, it takes a step with every value and stands between them: for what is always in sight
    property bool wanders: true
    /// Off, there is a readout only while one reads: for a curve with the newest figure written beside it
    property bool tells: true
    /// How far the readout may stand out at the right
    property real out: Theme.space5

    /// The place one reads, as a share of the width; below 0 the newest value
    property real place: -1
    readonly property bool reading: place >= 0
    /// The time at the right edge, in beats. It runs after `tick`
    property real at: tick
    /// The time the readout is on: a little before the edge, so that its point is seen whole while the curve wanders
    readonly property real when: Math.max(tick - values.length + 1, reading ? at - wide * (1 - place) : wanders ? at - 1.4 : at)

    readonly property int newest: values.length - 1
    function indexOf(time) { return newest - (tick - time) }
    function valueAt(time) { const v = values[Math.round(indexOf(time))]; return v === undefined ? NaN : v }

    /// While there are few values they fill the width, and the curve draws together as more come
    readonly property real wide: Math.max(Math.min(6, span), Math.min(span, at - (tick - values.length + 1)))
    readonly property real step: width / wide
    readonly property int base: Math.ceil(at)
    /// The highest value in view, on the scale of the caller
    readonly property real ceiling: {
        if (high !== 0) return high
        let most = least
        for (let i = Math.max(0, Math.floor(indexOf(base - wide - 1))); i <= Math.min(newest, indexOf(base)); i++) most = Math.max(most, values[i] * 1.12 || 0, quiet[i] * 1.12 || 0)
        return most
    }
    property real scale1: ceiling
    Behavior on scale1 { enabled: root.wanders && root.newest > 0; NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    property real scale0: low
    Behavior on scale0 { enabled: root.wanders && root.newest > 0; NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    readonly property real foot: Theme.space3
    readonly property real air: tells ? Theme.space4 + Theme.space1 : Theme.space2
    function py(value) {
        const share = Math.max(0, Math.min(1.2, (value - scale0) / Math.max(1e-6, scale1 - scale0)))
        return height - foot - Math.pow(share, bend) * (height - foot - air)
    }
    /// How high the curve stands at a time between two values: t solves the way of its bezier over the width
    function curveAt(time) {
        const place = indexOf(time), i = Math.max(0, Math.min(newest, Math.floor(place))), u = place - i, from = values[i], to = values[Math.min(newest, i + 1)]
        if (!(from >= 0 || from < 0)) return to >= 0 || to < 0 ? py(to) : height - foot
        if (u <= 0 || !(to >= 0 || to < 0)) return py(from)
        let t = u
        for (let k = 0; k < 5; k++) t -= (1.5 * t * (1 - t) + t * t * t - u) / (1.5 - 3 * t + 3 * t * t)
        return py(from) + (py(to) - py(from)) * t * t * (3 - 2 * t)
    }

    onTickChanged: go()
    onReadingChanged: go()
    onVisibleChanged: go()
    /// On to the newest value: at the speed of the values, faster where it has fallen behind. Out of sight it does not run
    function go() {
        run.stop()
        if (reading) return
        const far = tick - at
        if (far <= 0 || far > 3 * span || Theme.reducedMotion || !wanders || !visible || beat <= 0) { at = tick; return }
        // A little slower than the values come: it never stands and waits for a late one
        run.duration = far > 2.5 ? Theme.durReveal : far * beat + 60
        run.easing.type = far > 2.5 ? Easing.InOutQuad : Easing.Linear
        run.to = tick
        run.start()
    }
    NumberAnimation { id: run; target: root; property: "at" }

    implicitWidth: 480
    implicitHeight: 150
    focusPolicy: Qt.StrongFocus
    Keys.onPressed: event => {
        const now = reading ? place : 1 - 1 / wide, by = 1 / wide
        const to = ({ [Qt.Key_Left]: now - by, [Qt.Key_Right]: now + by, [Qt.Key_Home]: 0, [Qt.Key_End]: 1 })[event.key]
        if (event.key === Qt.Key_Escape && reading) place = -1
        else if (to !== undefined) place = Math.max(0, Math.min(1, to))
        else { event.accepted = false; return }
        event.accepted = true
    }
    onActiveFocusChanged: if (!activeFocus && !over.containsMouse) place = -1

    Accessible.role: Accessible.Chart
    Accessible.name: newest >= 0 ? figure(valueAt(reading ? when : tick)) + ", " + words(ago) : ""
    /// How long ago the value of the readout was, in seconds
    readonly property int ago: reading ? Math.round((at - when) * beat / 1000) : 0

    contentItem: Item {
        Item {
            anchors.fill: parent
            clip: true
            // It is drawn once for every value, a step wider than the view, and then only moved. Where it does not
            // wander there is nothing to keep it for
            ShaderEffect {
                id: strip
                visible: width > 0 && height > 0
                /// How many steps it holds of the 47 between 48 values
                readonly property int steps: Math.min(47, Math.ceil(root.wide) + 1)
                x: root.width - steps * root.step + (root.base - root.at) * root.step
                width: steps * root.step
                height: root.height
                layer.enabled: root.wanders
                layer.smooth: true

                /// 48 numbers, the last at the time `base`, as three matrices: a shader takes no list
                function sixteen(list, from) {
                    const m = [], off = root.indexOf(root.base) - 47 + from
                    // A matrix is written row by row here and read column by column there
                    for (let row = 0; row < 4; row++) for (let col = 0; col < 4; col++) { const v = list[off + col * 4 + row]; m.push(v >= 0 || v < 0 ? v : -1e9) }
                    return Qt.matrix4x4(...m)
                }
                property matrix4x4 a0: sixteen(root.values, 0)
                property matrix4x4 a1: sixteen(root.values, 16)
                property matrix4x4 a2: sixteen(root.values, 32)
                property matrix4x4 b0: sixteen(root.quiet, 0)
                property matrix4x4 b1: sixteen(root.quiet, 16)
                property matrix4x4 b2: sixteen(root.quiet, 32)
                property size size: Qt.size(width, height)
                property real pitch: root.step
                property real skip: 47 - steps
                property real foot: root.foot
                property real air: root.air
                property real low: root.scale0
                property real high: root.scale1
                property real bend: root.bend
                property real first: ((root.base - steps) % 10 + 10) % 10
                property real fine: 1 / Screen.devicePixelRatio
                property color ink: Theme.accentText
                property color halo: Theme.accent
                property color other: Theme.second
                property color dim: Theme.alpha(Theme.text, 1)
                fragmentShader: Qt.resolvedUrl("glowline.frag.qsb")
            }
        }

        // The place one reads
        Item {
            id: spot
            visible: root.newest >= 0 && !isNaN(root.valueAt(root.when))
            x: root.width - (root.at - root.when) * root.step
            y: root.newest >= 0 ? root.curveAt(root.when) : 0
            Rectangle { visible: root.reading; x: -width / 2; y: -parent.y; width: Theme.lineHair; height: root.height; color: Theme.alpha(Theme.accentText, 0.5) }
            Phase { anchors.centerIn: parent; width: 9; full: 1 }
        }
        Readout {
            id: readout
            visible: spot.visible && (root.tells || root.reading)
            // Over the point. While one reads it may stand over the edge, at rest it leaves alone what is written there
            x: Math.max(Theme.space2 - root.out, Math.min(root.width + root.out - width, spot.x - width / 2))
            y: Math.max(root.reading ? -Theme.space5 : -Theme.space2, spot.y - height - Theme.space4 - Theme.space1)
            // At rest it tells the newest value, also while the point is still on its way there. Unseen it has nothing
            // to say, so no words are set anew with every value
            text: visible ? root.figure(root.valueAt(root.reading ? root.when : root.tick)) : ""
            note: visible ? root.words(root.ago) : ""
        }

        MouseArea {
            id: over
            anchors.fill: parent
            hoverEnabled: true
            // Without the keyboard it takes no press either: that is for what it stands on
            acceptedButtons: root.focusPolicy === Qt.NoFocus ? Qt.NoButton : Qt.LeftButton
            cursorShape: Qt.CrossCursor
            function read() { root.place = Math.max(0, Math.min(1, mouseX / width)) }
            onPositionChanged: read()
            onEntered: read()
            onPressed: { root.forceActiveFocus(Qt.MouseFocusReason); read() }
            onExited: root.place = -1
        }
    }

    background: Item { FocusRing { target: root } }
}
