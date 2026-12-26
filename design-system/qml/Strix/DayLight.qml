// The day as fine strokes, each as high as the sun stands at its time and in the light of that hour, at
// night as high as the moon. The mark of the hour is pulled, or moved with the keys; Now takes it back to
// the clock. Under the strokes lie the appointments of the day.
//   DayLight { width: 1100; events: [{ from: 19, to: 21, text: "Dinner" }]
//              skyAt: hour => Heaven.heaven(midnight + hour * 36e5, lat, lon); onMoved: hour => … }
// `skyAt` answers for an hour of the day as Theme.sky does, { sun: { alt }, moon: { alt, lit } }. Without
// it the sun rises at six and stands 40 degrees high at noon.
import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T

Item {
    id: root

    /// The hour that is marked: 21.5 is half past nine in the evening
    property alias hour: track.value
    property var skyAt: hour => ({ sun: { alt: -40 * Math.cos(hour / 12 * Math.PI) }, moon: { alt: -30, lit: 0 } })
    /// The appointments: { from, to, text }, both ends as hours
    property var events: []
    /// The person moved the mark
    signal moved(real hour)

    readonly property var sky: skyAt(hour)
    readonly property string clock: clockOf(hour)
    /// What stands in the sky at that hour, in words
    readonly property string words: {
        const sun = Math.round(sky.sun.alt), moon = Math.round(sky.moon.alt)
        const high = n => n + (n === 1 ? " degree high" : " degrees high")
        return sun > 0 ? "The sun stands " + high(sun)
             : moon > 0 ? "The moon stands " + high(moon) + ", " + Math.round(sky.moon.lit * 100) + "% lit"
             : sun > -10 ? "Twilight" : "Only the stars"
    }
    function clockOf(h) {
        const m = Math.floor(h * 60 + 1e-6)
        return String(Math.floor(m / 60)).padStart(2, "0") + ":" + String(m % 60).padStart(2, "0")
    }
    /// Lets the mark travel to an hour
    function go(to) {
        travel.to = to
        travel.restart()
    }

    implicitWidth: 720
    implicitHeight: plates.y + plates.height

    NumberAnimation { id: travel; target: track; property: "value"; duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }

    Item {
        id: head
        width: parent.width
        height: figure.implicitHeight
        Label { id: figure; text: root.clock; textStyle: "title-lg" }
        Label {
            anchors { left: figure.right; leftMargin: Theme.space4; right: now.left; rightMargin: Theme.space3; baseline: figure.baseline }
            text: root.words
            color: Theme.textMuted
            elide: Text.ElideRight
        }
        Button {
            id: now
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            text: "Now"
            onClicked: {
                const d = new Date(), h = d.getHours() + d.getMinutes() / 60
                root.go(h)
                root.moved(h)
            }
        }
    }

    T.Slider {
        id: track

        /// From one stroke to the next, in hours: ten minutes, more where the strokes would touch
        readonly property real every: [1 / 6, 1 / 4, 1 / 3, 1 / 2].find(h => width * h / 24 >= 5) || 1
        readonly property var strokes: {
            const day = []
            for (let i = 0; i <= Math.round(24 / every); i++) day.push(root.skyAt(i * every))
            // The highest sun reaches the top, but a low one of winter is not drawn as high as one of summer
            const noon = Math.max(20, ...day.map(s => s.sun.alt))
            return day.map(s => {
                const sun = s.sun.alt, moon = Math.max(0, s.moon.alt)
                const night = 0.05 + 0.70 * moon / 70
                return { high: sun > 0 ? 0.19 + 0.81 * sun / noon : Math.max(night, 0.19 * (1 + sun / 11)),
                         ink: Theme.alpha(Theme.lightOf(s), sun > -11 ? 1 : moon > 0 ? 0.5 : 0.34) }
            })
        }

        y: head.height + Theme.space3
        width: parent.width
        height: 2 * Theme.control
        from: 0
        to: 24 - 1 / 60
        stepSize: 0.25
        focusPolicy: Qt.StrongFocus
        onPressedChanged: if (pressed) travel.stop()
        onMoved: root.moved(value)
        Keys.onPressed: event => {
            const by = ({ [Qt.Key_PageUp]: 2, [Qt.Key_PageDown]: -2 })[event.key]
            event.accepted = by !== undefined
            if (!by) return
            value = Math.max(from, Math.min(to, value + by))
            root.moved(value)
        }

        Accessible.name: "Time of day"
        Accessible.description: root.clock + ", " + root.words
        HoverHandler { cursorShape: Qt.SizeHorCursor }

        background: Item {
            Repeater {
                model: track.strokes.length
                Rectangle {
                    required property int index
                    readonly property var stroke: track.strokes[index] || ({ high: 0, ink: "transparent" })
                    x: Math.round(index / (track.strokes.length - 1) * (track.width - width))
                    y: track.height - height
                    width: Theme.lineBold
                    height: Math.round(stroke.high * track.height)
                    radius: width / 2
                    color: stroke.ink
                }
            }
            FocusRing { target: track; anchors.topMargin: -Theme.space3 }
        }
        handle: Rectangle {
            x: Math.round(track.visualPosition * (track.width - width))
            y: -Theme.space2
            width: Theme.lineBold
            height: track.height + 2 * Theme.space2
            radius: width / 2
            color: Theme.light
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Theme.light; blurMax: 32; shadowBlur: 0.6 }
        }
    }

    // The appointments. A short one is as wide as its words, and what would lie on another goes one row down
    FontMetrics { id: ruler; font.family: Theme.styles.caption.family; font.pixelSize: Theme.styles.caption.pixelSize; font.weight: Theme.styles.caption.weight }
    Item {
        id: plates
        readonly property var laid: {
            const ends = []
            return Array.from(root.events).sort((a, b) => a.from - b.from).map(e => {
                const wide = Math.max((e.to - e.from) / 24 * width, Math.ceil(ruler.advanceWidth(e.text)) + 2 * Theme.space3)
                const left = Math.max(0, Math.min(e.from / 24 * width, width - wide))
                let row = ends.findIndex(end => end + Theme.space1 <= left)
                if (row < 0) row = ends.length
                ends[row] = left + wide
                return { from: e.from, to: e.to, text: e.text, left: Math.round(left), wide: Math.round(wide), row: row }
            })
        }
        readonly property int rows: laid.reduce((n, e) => Math.max(n, e.row + 1), 0)

        y: track.y + track.height + Theme.space3
        width: parent.width
        height: rows ? rows * (Theme.control + Theme.space1) - Theme.space1 : 0
        Repeater {
            model: plates.laid.length
            Rectangle {
                id: plate
                required property int index
                readonly property var event: plates.laid[index] || ({ from: 0, to: 0, text: "", left: 0, wide: 0, row: 0 })
                readonly property bool past: event.to <= root.hour
                readonly property bool now: !past && event.from <= root.hour
                x: event.left
                y: event.row * (Theme.control + Theme.space1)
                width: event.wide
                height: Theme.control
                radius: Theme.radiusMd
                color: Theme.alpha(now ? Theme.surfaceRaised : Theme.surface, 0.84)
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                Lit { radius: plate.radius; edge: plate.past ? 0.4 : 1; lies: plate.now ? 2.4 : 0.6; dust: 0; answers: false }
                Label {
                    anchors { fill: parent; leftMargin: Theme.space3; rightMargin: Theme.space3 }
                    text: plate.event.text
                    textStyle: "caption"
                    color: plate.past ? Theme.textFaint : Theme.text
                    elide: Text.ElideRight
                }
            }
        }
    }
}
