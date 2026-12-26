// Values over time as a curve one runs along: the mark follows the pointer or the keys from value to value,
// and the value it is on stands over the curve as a large figure, with what it is beside it. When the
// pointer leaves, it goes back to the newest one.
//   LineChart { width: 630; values: [3, 23, 4, 80]; words: i => "commits on " + dates[i]
//               marks: [{ at: 1, text: "16 Nov" }] }
// Keys: Left and Right, Home and End. For a figure in passing, without a scale: Metric or Trace.
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T

T.Control {
    id: root

    /// Oldest first, from nought on
    property var values: []
    /// What stands beside the figure of the value `index`
    property var words: index => ""
    /// How a value is written
    property var figure: value => String(value)
    /// Names under the curve: { at: index, text }. Where they would touch, some are left out
    property var marks: []
    /// The top of the scale; 0 fits the highest value
    property real high: 0

    readonly property int newest: values.length - 1
    /// The value the mark is on, -1 for the newest
    property int picked: -1
    readonly property int at: picked < 0 ? newest : Math.min(picked, newest)
    readonly property real most: high > 0 ? high : Math.max(1e-9, ...values) * 1.05

    /// Runs with the mark: between two values it lies on the curve
    property real shown: at
    Behavior on shown { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    implicitWidth: 480
    implicitHeight: 320
    focusPolicy: Qt.StrongFocus
    Keys.onPressed: event => {
        const to = ({ [Qt.Key_Left]: at - 1, [Qt.Key_Right]: at + 1, [Qt.Key_Home]: 0, [Qt.Key_End]: newest })[event.key]
        event.accepted = to !== undefined
        if (event.accepted) picked = Math.max(0, Math.min(newest, to))
    }

    Accessible.role: Accessible.Chart
    Accessible.name: values.length ? figure(values[at]) + " " + words(at) : ""

    /// The value of the curve at a place between two values. It leaves every value level and arrives level
    /// at the next, as the bezier curve does that is drawn: t solves its way over the width
    function between(place) {
        const i = Math.max(0, Math.min(newest, Math.floor(place))), u = place - i
        if (u <= 0 || i >= newest) return values[i] || 0
        let t = u
        for (let k = 0; k < 5; k++) t -= (1.5 * t * (1 - t) + t * t * t - u) / (1.5 - 3 * t + 3 * t * t)
        return values[i] + (values[i + 1] - values[i]) * t * t * (3 - 2 * t)
    }

    contentItem: Item {
        Row {
            id: reading
            visible: root.values.length > 0
            spacing: Theme.space3
            Label { id: big; text: root.values.length ? root.figure(root.values[root.at]) : ""; textStyle: "title-lg" }
            Label { anchors.baseline: big.baseline; text: root.words(root.at); color: Theme.textMuted }
        }

        Item {
            id: plot
            readonly property real side: Theme.space2
            readonly property real ground: height - Theme.space5
            readonly property real ceiling: Theme.space3
            readonly property real step: (width - 2 * side) / Math.max(1, root.newest)
            function px(i) { return side + i * step }
            function py(v) { return ground - v / root.most * (ground - ceiling) }

            anchors { left: parent.left; right: parent.right; top: reading.bottom; bottom: parent.bottom }

            Rectangle { x: plot.side; y: plot.ground; width: plot.width - 2 * plot.side; height: Theme.lineHair; color: Theme.rowLine }

            // The strokes under the curve run out towards the ground
            Repeater {
                model: root.values.length > 1 ? Math.max(0, Math.floor((plot.width - 2 * plot.side) / 5) + 1) : 0
                Rectangle {
                    id: stroke
                    required property int index
                    x: plot.side + index * 5
                    y: Math.round(plot.py(root.between(index * 5 / plot.step)))
                    width: Theme.lineBold
                    height: Math.max(0, plot.ground - y)
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.alpha(Theme.accentText, 0.42 * stroke.height / Math.max(1, plot.ground - plot.ceiling)) }
                        GradientStop { position: 1; color: Theme.alpha(Theme.accentText, 0) }
                    }
                }
            }

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                visible: root.values.length > 1
                ShapePath {
                    strokeColor: Theme.accentText
                    strokeWidth: 1.8
                    fillColor: "transparent"
                    joinStyle: ShapePath.RoundJoin
                    capStyle: ShapePath.RoundCap
                    PathSvg {
                        path: root.values.map((v, i) => {
                            const x = plot.px(i), y = plot.py(v), m = plot.px(i - 0.5)
                            return i ? `C${m} ${plot.py(root.values[i - 1])} ${m} ${y} ${x} ${y}` : `M${x} ${y}`
                        }).join("")
                    }
                }
            }

            // The mark
            Rectangle {
                visible: root.values.length > 0
                x: plot.px(root.shown) - width / 2
                y: ball.y + ball.height / 2
                width: Theme.lineHair
                height: plot.ground - y
                color: Theme.alpha(Theme.accentText, 0.7)
            }
            Phase {
                id: ball
                visible: root.values.length > 0
                x: plot.px(root.shown) - width / 2
                y: plot.py(root.between(root.shown)) - height / 2
                width: 10
                full: 1
            }

            FontMetrics { id: ruler; font.family: Theme.styles.micro.family; font.pixelSize: Theme.styles.micro.pixelSize; font.weight: Theme.styles.micro.weight }
            Repeater {
                id: names
                /// Every how manieth name has room
                readonly property int every: {
                    if (root.marks.length < 2) return 1
                    const room = Math.max(...root.marks.map(m => ruler.advanceWidth(m.text))) + Theme.space3
                    return Math.max(1, Math.ceil(room / ((root.marks[root.marks.length - 1].at - root.marks[0].at) / (root.marks.length - 1) * plot.step)))
                }
                model: root.marks
                Label {
                    required property int index
                    required property var modelData
                    visible: index % names.every === 0
                    x: Math.max(0, Math.min(plot.width - width, plot.px(modelData.at) - width / 2))
                    y: plot.ground + Theme.space2
                    text: modelData.text
                    textStyle: "micro"
                    color: Theme.textFaint
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.CrossCursor
                function read() { root.picked = Math.max(0, Math.min(root.newest, Math.round((mouseX - plot.side) / plot.step))) }
                onPositionChanged: read()
                onPressed: { root.forceActiveFocus(Qt.MouseFocusReason); read() }
                onExited: root.picked = -1
            }
        }
    }

    background: Item { FocusRing { target: root } }
}
