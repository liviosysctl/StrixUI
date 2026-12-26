// From a first to a last day: pulled over the days of a month, or pressed one after the other, so that the
// last one may lie in another month. The days between them lie in the light.
//   DateRange { from: new Date(2026, 11, 28); to: new Date(2027, 0, 1); onChosen: (from, to) => … }
// Without `to` it waits for the last day, without `from` nothing is chosen. For one day: Calendar.
// Keys: the arrows walk from day to day, Page Up and Page Down from month to month, Return takes the day,
// Escape lets go of a first day.
import QtQuick
import QtQuick.Templates as T

Column {
    id: root

    /// Any day of the month shown
    property date month: isNaN(from) ? today : from
    property date today: new Date()
    property date from: none
    property date to: none
    /// Both ends are chosen
    signal chosen(date from, date to)

    readonly property date none: new Date(NaN)
    /// The first day is taken and the last one not yet
    readonly property bool waits: !isNaN(from) && isNaN(to)
    /// Where the hand or the keys are: while it waits, the light reaches there
    property date lead: none

    /// The day as a number, so that days can be counted
    function number(day) { return isNaN(day) ? NaN : Math.round(Date.UTC(day.getFullYear(), day.getMonth(), day.getDate()) / 864e5) }
    readonly property int start: number(count.days[0])
    readonly property real first: number(from) - start
    readonly property real last: waits ? Math.max(first, number(lead) - start || 0) : number(to) - start
    /// How many days it covers
    readonly property int length: isNaN(from) || isNaN(to) ? 0 : number(to) - number(from) + 1

    function take(day) {
        if (root.waits && root.number(day) >= root.number(root.from)) {
            root.to = day
            root.chosen(root.from, root.to)
        } else {
            root.from = day
            root.to = root.none
        }
    }
    function turn(by) { root.month = count.turned(by) }

    width: 7 * (Theme.control + Theme.space2)
    spacing: Theme.space1

    MonthDays {
        id: count
        property real was: NaN
        month: root.month
        // The new month comes in from the side it stands on
        onMonthChanged: {
            const now = month.getFullYear() * 12 + month.getMonth()
            if (!isNaN(was) && now !== was) { slide.from = (now > was ? 1 : -1) * Theme.space4; arrive.restart() }
            was = now
        }
    }

    Item {
        width: parent.width
        height: Theme.control
        Label { x: Theme.space2; text: count.title; textStyle: "aside"; anchors.verticalCenter: parent.verticalCenter }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            IconButton { iconName: "chevron-left"; Accessible.name: "Month before"; onClicked: root.turn(-1) }
            IconButton { iconName: "chevron-right"; Accessible.name: "Next month"; onClicked: root.turn(1) }
        }
    }

    Row {
        Repeater {
            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
            Label { required property string modelData; width: root.width / 7; height: Theme.space5; text: modelData; textStyle: "micro"; color: Theme.textFaint; horizontalAlignment: Text.AlignHCenter }
        }
    }

    T.Control {
        id: grid

        /// The day the keys stand on
        property date at: isNaN(root.from) ? root.today : root.from
        readonly property real wide: width / 7
        readonly property int tall: Theme.control + Theme.space1 / 2
        /// The edge of the round marks
        readonly property int disc: Theme.control - Theme.space1

        width: parent.width
        height: 6 * tall
        focusPolicy: Qt.StrongFocus

        function walk(day) {
            at = day
            root.lead = day
            if (day.getMonth() !== root.month.getMonth() || day.getFullYear() !== root.month.getFullYear()) root.month = new Date(day.getFullYear(), day.getMonth(), 1)
        }
        Keys.onPressed: event => {
            const by = ({ [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -7, [Qt.Key_Down]: 7 })[event.key]
            const months = ({ [Qt.Key_PageUp]: -1, [Qt.Key_PageDown]: 1 })[event.key]
            const y = at.getFullYear(), m = at.getMonth()
            event.accepted = true
            if (by) walk(new Date(y, m, at.getDate() + by))
            // The 31st of a month becomes the last day of a shorter one
            else if (months) walk(new Date(y, m + months, Math.min(at.getDate(), new Date(y, m + months + 1, 0).getDate())))
            else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) root.take(at)
            else if (event.key === Qt.Key_Escape && root.waits) root.from = root.none
            else event.accepted = false
        }

        Accessible.role: Accessible.Table
        Accessible.name: count.title
        Accessible.description: root.length ? root.from.toDateString() + " to " + root.to.toDateString() : ""

        ParallelAnimation {
            id: arrive
            NumberAnimation { id: slide; target: days; property: "x"; to: 0; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { target: days; property: "opacity"; from: 0; to: 1; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        }

        Item {
            id: days
            width: parent.width
            height: parent.height

            // The light on the days, one piece for every week. It runs on where the week ends
            Repeater {
                model: 6
                Rectangle {
                    required property int index
                    readonly property real low: Math.max(root.first, 7 * index)
                    readonly property real high: Math.min(root.last, 7 * index + 6)
                    readonly property bool lies: low < high || low === high && root.first < root.last
                    readonly property real rim: (grid.wide - height) / 2
                    x: lies ? (low - 7 * index) * grid.wide + (low === root.first ? rim : 0) : 0
                    width: lies ? (high - low + 1) * grid.wide - (low === root.first ? rim : 0) - (high === root.last ? rim : 0) : 0
                    y: index * grid.tall + (grid.tall - height) / 2
                    height: grid.disc
                    radius: height / 2
                    color: Theme.alpha(Theme.accentText, root.waits ? 0.10 : 0.18)
                    visible: lies
                }
            }

            Repeater {
                model: count.days
                Item {
                    id: cell
                    required property date modelData
                    required property int index
                    readonly property bool end: index === root.first || index === root.last && !root.waits
                    readonly property bool within: index >= root.first && index <= root.last
                    readonly property bool out: modelData.getMonth() !== root.month.getMonth()
                    readonly property bool hovered: hand.containsMouse && hand.over === index
                    x: index % 7 * grid.wide
                    y: Math.floor(index / 7) * grid.tall
                    width: grid.wide
                    height: grid.tall
                    Rectangle {
                        anchors.centerIn: parent
                        width: grid.disc
                        height: width
                        radius: width / 2
                        color: Theme.fieldOver
                        visible: cell.hovered && !cell.end
                    }
                    // Both ends are full moons, today is a new one
                    Loader {
                        anchors.centerIn: parent
                        active: cell.end || root.number(cell.modelData) === root.number(root.today)
                        sourceComponent: Phase {
                            width: grid.disc
                            ink: LightFall.glow
                            glow: 0.5
                            full: cell.end ? 1 : 0
                            Behavior on full { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                        }
                    }
                    Label {
                        anchors.centerIn: parent
                        text: cell.modelData.getDate()
                        textStyle: "caption"
                        font.weight: cell.end ? Font.DemiBold : Font.Normal
                        color: cell.end ? Theme.inkOnLight : cell.out && !cell.within ? Theme.textFaint : Theme.text
                    }
                }
            }

            Item {
                readonly property int index: root.number(grid.at) - root.start
                visible: index >= 0 && index < 42
                x: index % 7 * grid.wide + (grid.wide - width) / 2
                y: Math.floor(index / 7) * grid.tall + (grid.tall - height) / 2
                width: grid.disc
                height: width
                FocusRing { target: grid; radius: height / 2 }
            }
        }

        MouseArea {
            id: hand
            /// The day it is on, and the one it was pressed on
            readonly property int over: Math.max(0, Math.min(6, Math.floor(mouseX / grid.wide))) + 7 * Math.max(0, Math.min(5, Math.floor(mouseY / grid.tall)))
            property date held: root.none
            anchors.fill: parent
            hoverEnabled: true
            // Pulling over the weeks is not pulling the page
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            onOverChanged: {
                const day = count.days[over]
                root.lead = day
                if (!pressed) return
                const back = root.number(day) < root.number(held)
                root.from = back ? day : held
                root.to = back ? held : root.number(day) === root.number(held) ? root.none : day
            }
            onPressed: {
                const day = count.days[over]
                grid.at = day
                if (root.waits && root.number(day) >= root.number(root.from)) {
                    held = root.from
                    root.to = day
                } else {
                    held = day
                    root.from = day
                    root.to = root.none
                }
            }
            onReleased: if (!root.waits) root.chosen(root.from, root.to)
        }
    }
}
