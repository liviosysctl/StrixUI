// The panel that grows out of a plate of the top bar: the plate goes on downwards, so the panel
// has no head of its own and the corner under the plate stays square. First the one reading,
// large, with its unit and a line that says what it is; beside it at most one control. Under it
// the sections, each a row that opens in place (PanelSection).
//   Panel { joins: "right"; reading: "62"; unit: "%"; caption: "Volume, speakers"
//       aside: Switch { checked: true }
//       PanelSection { title: "Output"; summary: "Speakers"; ListRow { text: "Headphones" } } }
import QtQuick

Surface {
    id: root

    property string reading
    property string unit
    property string caption
    /// The top corner that joins the plate of the bar: left, right, both (a panel as wide as the
    /// plate) or none
    property string joins: "left"
    /// One control beside the reading: a switch, a button
    property alias aside: aside.data
    default property alias sections: sections.data

    implicitWidth: 340
    implicitHeight: sections.y + sections.height + inset
    inset: Theme.space2
    stage: true
    squareTopLeft: joins === "left" || joins === "both"
    squareTopRight: joins === "right" || joins === "both"

    Row {
        id: head
        x: root.inset + Theme.space2
        y: root.inset + Theme.space1
        spacing: Theme.space2
        // A long reading (the name of a network) is cut short, so the words beside it stay
        Label {
            id: big
            text: root.reading
            textStyle: "emblem"
            elide: Text.ElideRight
            width: Math.min(implicitWidth, root.width - 2 * head.x - aside.width - beside.width - 2 * Theme.space2)
        }
        Column {
            id: beside
            anchors.bottom: big.bottom
            anchors.bottomMargin: Theme.space1
            Label { text: root.unit; textStyle: "caption"; color: Theme.textMuted; visible: text !== "" }
            Label { text: root.caption; textStyle: "caption"; color: Theme.textMuted }
        }
    }
    Item {
        id: aside
        anchors.right: parent.right
        anchors.rightMargin: root.inset + Theme.space2
        anchors.verticalCenter: head.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }
    Column {
        id: sections
        x: root.inset
        y: head.y + head.height + Theme.space3
        width: parent.width - 2 * root.inset
    }
}
