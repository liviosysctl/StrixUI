// Two to four short options, one always chosen. The labels never move; the thumb (Thumb) runs to the chosen one.
// model: ["Dark", "Light"] or [{ text: "Light", enabled: false, icon: "sun" }]
// A press chooses at once. Where `currentIndex` is bound to a value it stays bound, so it follows the
// value when that changes from elsewhere.
import QtQuick
import QtQuick.Templates as T

Rectangle {
    id: root

    property var model: []
    property alias currentIndex: held.currentIndex
    signal activated(int index)
    function choose(index) { held.setCurrentIndex(index); root.activated(index) }
    /// An arrow goes to the next one that can be chosen, and the keyboard goes with it
    function step(from, by) {
        let i = from + by
        while (i >= 0 && i < rep.count && !rep.itemAt(i).enabled) i += by
        if (i < 0 || i >= rep.count) return
        rep.itemAt(i).forceActiveFocus(by > 0 ? Qt.TabFocusReason : Qt.BacktabFocusReason)
        root.choose(i)
    }

    // Holds the index: writing it from here would end the binding of whoever set it, and
    // setCurrentIndex of a Container is made not to
    T.Container { id: held; visible: false; currentIndex: 0 }

    /// The thumb stands one step inside the track
    readonly property int inset: Theme.space1

    function entry(i) { const m = model[i]; return typeof m === "string" ? { text: m } : m }

    implicitWidth: row.implicitWidth + 2 * inset
    implicitHeight: Theme.control
    radius: Theme.radiusMd
    color: Theme.fieldGround

    Thumb {
        y: root.inset
        height: root.height - 2 * root.inset
        off: root.inset
        at: rep.count > root.currentIndex ? rep.itemAt(root.currentIndex) : null
    }

    Row {
        id: row
        x: root.inset
        y: root.inset
        Repeater {
            id: rep
            model: root.model.length
            T.AbstractButton {
                id: seg
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                readonly property var e: root.entry(index)
                readonly property bool selected: index === root.currentIndex
                height: root.height - 2 * root.inset
                leftPadding: Theme.space3
                rightPadding: Theme.space3
                implicitWidth: leftPadding + rightPadding + label.implicitWidth + (e.icon ? Theme.icon + Theme.space2 : 0)
                enabled: e.enabled !== false
                opacity: enabled ? 1 : Theme.dimDisabled
                hoverEnabled: true
                focusPolicy: Qt.StrongFocus
                onClicked: root.choose(index)
                Keys.onLeftPressed: root.step(index, -1)
                Keys.onRightPressed: root.step(index, 1)
                contentItem: Row {
                    spacing: Theme.space2
                    Icon { visible: !!seg.e.icon; name: seg.e.icon || ""; hovered: seg.hovered; tinted: !seg.selected; color: label.color; anchors.verticalCenter: parent.verticalCenter }
                    Label {
                        id: label
                        text: seg.e.text
                        textStyle: "label"
                        font.weight: Font.Medium
                        color: seg.selected ? Theme.text : seg.hovered ? Theme.text : Theme.textMuted
                        anchors.verticalCenter: parent.verticalCenter
                        Behavior on color { ColorAnimation { duration: Theme.durBase } }
                    }
                }
                background: Item { FocusRing { target: seg; targetRadius: Theme.radiusSm } }
            }
        }
    }
}
