// What can be done to several things at once: a bar that comes up as soon as one of them is picked, says how
// many there are and goes when none is left. Put it over the lower end of the list.
//   PickBar { anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
//             count: list.picked.length; actions: [{ text: "Move", icon: "calendar" }, { text: "Delete", icon: "trash-2" }]
//             onActed: index => …; onCleared: list.picked = [] }
// Escape in it picks none. For one thing: the buttons of its row, or a Menu.
import QtQuick

Surface {
    id: root

    property int count: 0
    /// { text, icon }, the most common one first
    property var actions: []
    signal acted(int index)
    signal cleared()

    readonly property bool open: count > 0
    /// 0 gone, 1 there
    property real here: open ? 1 : 0
    Behavior on here { NumberAnimation { duration: root.open ? Theme.durSlow : Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: root.open ? Theme.easeOut : Theme.easeIn } }
    // While it goes it says what it said last
    property int said: 0
    onCountChanged: if (count > 0) said = count

    /// What had the keyboard before the bar: it gets it back when the bar goes
    property Item before
    readonly property Item focused: Window.activeFocusItem
    function holds(item) {
        while (item && item !== root) item = item.parent
        return item === root
    }
    onFocusedChanged: if (focused && !holds(focused)) before = focused
    onOpenChanged: if (!open && holds(focused) && before) before.forceActiveFocus(Qt.BacktabFocusReason)

    implicitWidth: row.implicitWidth + 2 * inset + Theme.space5
    implicitHeight: Theme.control + 2 * inset
    elevation: "window"
    inset: Theme.space2
    tint: Theme.surfaceRaised
    visible: here > 0
    opacity: here
    transform: Translate { y: Theme.reducedMotion ? 0 : (1 - root.here) * Theme.space4 }

    Keys.onEscapePressed: root.cleared()

    // It stands in the light like what is picked
    Lit { radius: root.radius; edge: 0; lies: 2; dust: 0; answers: false }

    Ticker {
        id: figure
        anchors { left: parent.left; leftMargin: Theme.space4; verticalCenter: parent.verticalCenter }
        textStyle: "heading"
        text: String(root.said)
    }
    Label {
        anchors { left: figure.right; leftMargin: Theme.space1; right: row.left; rightMargin: Theme.space2; verticalCenter: parent.verticalCenter }
        text: "chosen"
        textStyle: "heading"
        elide: Text.ElideRight
    }
    Row {
        id: row
        anchors { right: parent.right; rightMargin: root.inset; verticalCenter: parent.verticalCenter }
        Repeater {
            model: root.actions
            Button {
                required property int index
                required property var modelData
                variant: "quiet"
                text: modelData.text
                iconName: modelData.icon || ""
                onClicked: if (root.open) root.acted(index)
            }
        }
        IconButton { iconName: "x"; Accessible.name: "Choose none"; onClicked: root.cleared() }
    }
}
