// The head of a page that fills a window, a page of Settings: its one reading, large, with its unit
// and a line that says what it is, as a Panel opens. The reading is the state of the page where it
// has one (the network it is on, the volume), else its name. At most one control stands at its
// right, on the line of the reading.
//   PageHead { reading: "62"; unit: "%"; caption: "Sound, speakers" }
//   PageHead { reading: "Hotkeys"; caption: "Every key, and keys of your own"; aside: Button { text: "Add" } }
import QtQuick

Item {
    id: root

    property string reading
    property string unit
    property string caption
    property alias aside: aside.data

    implicitWidth: 480
    implicitHeight: Math.max(big.height, beside.height + Theme.space1, aside.height)

    // The reading takes what it needs, up to most of the line; the words beside it the rest
    readonly property real room: width - aside.width - 2 * Theme.space3
    Label {
        id: big
        anchors.bottom: parent.bottom
        text: root.reading
        textStyle: "emblem"
        elide: Text.ElideRight
        width: Math.min(implicitWidth, root.room * 0.7)
    }
    Column {
        id: beside
        anchors.left: big.right
        anchors.leftMargin: Theme.space4
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.space2 - 1
        Label { visible: root.unit !== ""; text: root.unit; textStyle: "caption"; color: Theme.textMuted }
        Label {
            width: Math.min(implicitWidth, root.room - big.width - Theme.space3)
            visible: root.caption !== ""
            text: root.caption
            textStyle: "body"
            color: Theme.textMuted
            wrapMode: Text.WordWrap
        }
    }
    Item {
        id: aside
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.space2 - 2
        width: childrenRect.width
        height: childrenRect.height
    }
}
