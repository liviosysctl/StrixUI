// A wheel of values, or several beside one another: turned with the pointer, the wheel of the mouse and the
// keys. Without anything else it is a time, hours and minutes by five.
//   Drum { at: [21, 8]; onTurned: note.at = text }                                       // "21:40"
//   Drum { between: ""; wheels: [{ name: "Day", values: ["Monday", "Tuesday", "Friday"] }] }
// Keys: Up and Down turn, Home and End go to the first and the last value, Left and Right change the wheel.
import QtQuick
import QtQuick.Templates as T

Item {
    id: root

    /// The wheels, each { name, values }
    property var wheels: [{ name: "Hour", values: root.numbers(24, 1) }, { name: "Minute", values: root.numbers(12, 5) }]
    /// What stands between two wheels
    property string between: ":"
    /// Which value of every wheel is chosen
    property var at: wheels.map(() => 0)
    /// What is chosen, as one word
    readonly property string text: wheels.map((w, i) => w.values[at[i] || 0]).join(between)
    /// The person turned a wheel
    signal turned(int wheel, int index)

    /// `count` values, `by` apart, with two digits: 00, 05, 10
    function numbers(count, by) { return Array.from({ length: count }, (_, i) => String(i * by).padStart(2, "0")) }

    readonly property var face: Theme.styles["title-lg"]
    /// The height of one value; three and a half of them are seen
    readonly property int step: face.lineHeight

    implicitWidth: row.width + 2 * Theme.space3
    implicitHeight: Math.round(3.5 * step)

    FontMetrics { id: ruler; font.family: root.face.family; font.pixelSize: root.face.pixelSize; font.weight: root.face.weight }

    // The chosen values lie in the light
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.step + Theme.space2
        radius: Theme.radiusMd
        color: Theme.chosen
        Lit { radius: parent.radius; lies: 2.4; dust: 0; answers: false; ink: LightFall.glow }
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        Repeater {
            id: all
            model: root.wheels.length
            Row {
                id: slot
                required property int index
                readonly property alias wheel: wheel
                height: row.height
                Label {
                    visible: slot.index > 0 && root.between !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.between
                    textStyle: "title-lg"
                    color: Theme.textMuted
                }
                T.Control {
                    id: wheel
                    readonly property var values: root.wheels[slot.index].values
                    readonly property int want: root.at[slot.index] || 0
                    width: Math.max(Theme.space8 + Theme.space4, Math.ceil(Math.max(...values.map(v => ruler.advanceWidth(v)))) + 2 * Theme.space3)
                    height: row.height
                    focusPolicy: Qt.StrongFocus
                    onWantChanged: if (list.ready) list.currentIndex = want

                    function turn(by) { list.currentIndex = Math.max(0, Math.min(values.length - 1, list.currentIndex + by)) }
                    Keys.onPressed: event => {
                        const by = ({ [Qt.Key_Down]: 1, [Qt.Key_Up]: -1, [Qt.Key_Home]: -values.length, [Qt.Key_End]: values.length })[event.key]
                        const next = all.itemAt(slot.index + (event.key === Qt.Key_Right ? 1 : event.key === Qt.Key_Left ? -1 : 0))
                        event.accepted = by !== undefined || !!next && next !== slot
                        if (by) turn(by)
                        else if (event.accepted) next.wheel.forceActiveFocus(Qt.TabFocusReason)
                    }

                    Accessible.role: Accessible.SpinBox
                    Accessible.name: root.wheels[slot.index].name || ""
                    Accessible.description: values[want] || ""

                    ListView {
                        id: list
                        anchors.fill: parent
                        clip: true
                        model: wheel.values
                        snapMode: ListView.SnapToItem
                        highlightRangeMode: ListView.StrictlyEnforceRange
                        preferredHighlightBegin: (height - root.step) / 2
                        preferredHighlightEnd: (height + root.step) / 2
                        highlightMoveDuration: Theme.durBase
                        highlightMoveVelocity: -1
                        // A wheel turned past its last value comes back from there, not from far away
                        boundsMovement: Flickable.FollowBoundsBehavior
                        maximumFlickVelocity: 40 * root.step
                        // The view moves while it is laid out: only then does it stand on the chosen value
                        property bool ready: false
                        Component.onCompleted: {
                            forceLayout()
                            currentIndex = wheel.want
                            contentY = wheel.want * root.step - preferredHighlightBegin
                            ready = true
                        }
                        onCurrentIndexChanged: {
                            if (!ready || currentIndex < 0 || currentIndex === wheel.want) return
                            const next = root.wheels.map((_, i) => root.at[i] || 0)
                            next[slot.index] = currentIndex
                            root.at = next
                            root.turned(slot.index, currentIndex)
                        }
                        delegate: Item {
                            id: value
                            required property int index
                            required property string modelData
                            /// How far it stands from the middle, in values
                            readonly property real away: (y - list.contentY + height / 2 - list.height / 2) / height
                            width: list.width
                            height: root.step
                            // It bends away and goes dark
                            opacity: Math.max(0, 1 - 0.62 * Math.abs(away))
                            Label {
                                anchors.fill: parent
                                text: value.modelData
                                textStyle: "title-lg"
                                horizontalAlignment: Text.AlignHCenter
                                transform: [
                                    Scale { origin.x: value.width / 2; origin.y: value.height / 2; xScale: 1 - Math.min(0.4, Math.abs(value.away) * 0.16); yScale: xScale },
                                    Rotation {
                                        origin.x: value.width / 2; origin.y: value.height / 2; axis { x: 1; y: 0; z: 0 }
                                        angle: Theme.reducedMotion ? 0 : -34 * Math.max(-2, Math.min(2, value.away)); distanceToPlane: 300 }
                                ]
                            }
                            TapHandler { onTapped: list.currentIndex = value.index }
                        }
                    }
                    // One notch, one value. A touchpad sends parts of one: they are added up
                    WheelHandler {
                        property real rest: 0
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: event => {
                            rest -= event.angleDelta.y / 120
                            const by = Math.trunc(rest)
                            if (!by) return
                            rest -= by
                            wheel.turn(by)
                        }
                    }
                    HoverHandler { cursorShape: list.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor }
                    Item {
                        anchors.centerIn: parent
                        width: parent.width - Theme.space3
                        height: root.step - Theme.space2
                        FocusRing { target: wheel }
                    }
                }
            }
        }
    }
}
