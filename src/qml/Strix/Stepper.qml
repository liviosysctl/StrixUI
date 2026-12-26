// A figure with less and more. Held, a button runs, and faster the longer it is held. The figure can be
// typed as well: press on it, or go to it with Tab, and write.
//   Stepper { value: 30; from: 0; to: 99; name: "Days"; onModified: value => backups.days = value }
// Keys on the figure: the digits, Up and Down, Page Up and Page Down by ten, Return ends typing, Escape
// takes back what was typed. For a value one feels rather than counts: Slider.
import QtQuick
import QtQuick.Templates as T

Row {
    id: root

    property int value: 0
    property int from: 0
    property int to: 99
    property int step: 1
    /// What it counts, for who does not see it: "Days"
    property string name
    /// The person changed the value
    signal modified(int value)

    /// How long a held button waits before it runs, and how fast it gets, in ms from step to step.
    /// Not a motion: it stays under reduced motion
    readonly property int patience: 420
    readonly property int quickest: 60

    function set(to) {
        const next = Math.max(root.from, Math.min(root.to, to))
        if (next === root.value) return
        root.value = next
        root.modified(next)
    }
    function add(by) {
        figure.finish()
        root.set(root.value + by * root.step)
    }

    spacing: Theme.space3

    Timer {
        id: run
        property int by: 0
        onTriggered: {
            root.add(by)
            interval = Math.max(root.quickest, interval * 0.78)
            restart()
        }
    }

    component Push: Button {
        required property int by
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.control
        // At its end it only fades, so that the keyboard does not lose its place
        opacity: root.value === (by < 0 ? root.from : root.to) ? Theme.dimDisabled : 1
        onPressedChanged: {
            run.stop()
            if (!pressed) return
            root.add(by)
            run.by = by
            run.interval = root.patience
            run.start()
        }
    }

    // One figure of the value on its wheel: `at` 3.2 is a three that is a fifth on its way to the four
    component Digit: Item {
        id: digit
        property real at: 0
        /// The first figure: where it is nought nothing is written, and it takes no room
        property bool leads: false
        readonly property int low: Math.floor(at + 1e-4)
        readonly property real off: Math.max(0, at - low)
        // Each figure is as wide as it is, so that nothing moves when one begins to type
        width: gone.implicitWidth + (next.implicitWidth - gone.implicitWidth) * off
        height: size.s.lineHeight
        clip: true
        Label { id: gone; anchors.horizontalCenter: parent.horizontalCenter; textStyle: size.textStyle; text: digit.leads && digit.low === 0 ? "" : digit.low % 10; y: (digit.height - size.implicitHeight) / 2 - digit.off * digit.height }
        Label { id: next; anchors.horizontalCenter: parent.horizontalCenter; textStyle: size.textStyle; text: (digit.low + 1) % 10; y: (digit.height - size.implicitHeight) / 2 + (1 - digit.off) * digit.height; visible: digit.off > 0 }
    }

    Push { by: -1; iconName: "minus"; Accessible.name: "Less" }

    T.Control {
        id: figure

        /// What is written while it is typed. `fresh`: the next digit begins anew
        property bool writing: false
        property bool fresh: false
        property string typed
        property int before: 0

        /// Rolls to the value
        property real shown: root.value
        Behavior on shown {
            enabled: !figure.writing
            NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        }
        readonly property int most: Math.max(String(Math.abs(root.from)).length, String(Math.abs(root.to)).length)
        readonly property int places: Math.max(String(Math.abs(root.value)).length, String(Math.ceil(Math.abs(shown) - 1e-4)).length)

        function begin() {
            if (writing) return
            before = root.value
            typed = String(root.value)
            fresh = true
            writing = true
        }
        function write(text) {
            begin()
            typed = fresh || typed.replace("-", "").length >= most ? text : typed + text
            read()
        }
        function erase() {
            begin()
            typed = typed.slice(0, -1)
            read()
        }
        // What lies in the range counts at once, the rest is brought into it at the end
        function read() {
            fresh = false
            const n = /[0-9]/.test(typed) ? Number(typed) : NaN
            if (n >= root.from && n <= root.to) root.set(n)
        }
        function finish() {
            if (!writing) return
            writing = false
            if (/[0-9]/.test(typed)) root.set(Number(typed))
        }

        anchors.verticalCenter: parent.verticalCenter
        // As wide as its widest value, so that the buttons stay where they are
        width: (Math.max(2, most) + (root.from < 0 ? 1 : 0)) * size.implicitWidth + 2 * Theme.space2
        height: size.s.lineHeight
        focusPolicy: Qt.StrongFocus
        onActiveFocusChanged: if (!activeFocus) finish()

        Keys.onPressed: event => {
            const by = ({ [Qt.Key_Up]: 1, [Qt.Key_Down]: -1, [Qt.Key_PageUp]: 10, [Qt.Key_PageDown]: -10 })[event.key]
            event.accepted = true
            if (by) root.add(by)
            else if (/^[0-9]$/.test(event.text) || event.text === "-" && root.from < 0) write(event.text)
            else if (event.key === Qt.Key_Backspace) erase()
            else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && writing) finish()
            else if (event.key === Qt.Key_Escape && writing) { writing = false; root.set(before) }
            else event.accepted = false
        }

        Accessible.role: Accessible.SpinBox
        Accessible.name: root.name
        Accessible.description: String(root.value)

        HoverHandler { cursorShape: Qt.IBeamCursor }
        TapHandler { onTapped: { figure.forceActiveFocus(Qt.MouseFocusReason); figure.begin() } }

        Label { id: size; textStyle: "emblem"; text: "0"; visible: false }
        Row {
            anchors.centerIn: parent
            visible: !figure.writing
            Label { visible: root.value < 0; textStyle: size.textStyle; text: "−"; height: size.s.lineHeight }
            Repeater {
                model: figure.places
                Digit {
                    required property int index
                    readonly property real unit: Math.pow(10, figure.places - 1 - index)
                    readonly property real all: Math.abs(figure.shown)
                    // A figure moves on while the one behind it goes from nine to nought
                    at: unit === 1 ? all : Math.floor(all / unit + 1e-6) + Math.max(0, (all + 1e-6) % unit - (unit - 1))
                    leads: index === 0 && figure.places > 1
                }
            }
        }
        Row {
            anchors.centerIn: parent
            visible: figure.writing
            Label { textStyle: size.textStyle; text: figure.typed.replace("-", "−"); height: size.s.lineHeight }
            // Where one writes
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: Theme.lineBold; height: Theme.control; radius: width / 2; color: Theme.accentText }
        }
        FocusRing { target: figure }
    }

    Push { by: 1; iconName: "plus"; Accessible.name: "More" }
}
