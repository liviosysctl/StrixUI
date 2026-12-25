// One section of a Panel: a row with its title and, in a few words, what it holds. A press opens
// it in place; the row then stands over its content, and the words at the right go.
//   PanelSection { title: "Networks"; summary: "3 in reach"; ListRow { text: "Home-5G" } }
import QtQuick
import QtQuick.Templates as T

Item {
    id: root

    property string title
    property string summary
    property bool open: false
    default property alias content: body.data

    width: parent ? parent.width : implicitWidth
    implicitWidth: 300
    implicitHeight: head.height + (open ? body.height + Theme.space2 : 0)
    height: implicitHeight
    Behavior on implicitHeight { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    Rectangle { width: parent.width; height: Theme.lineHair; color: Theme.alpha(Theme.text, 0.1) }

    T.AbstractButton {
        id: head
        width: parent.width
        height: Theme.control + Theme.space1
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        onClicked: root.open = !root.open
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        background: Rectangle {
            y: Theme.space1 / 2
            height: Theme.control
            width: parent.width
            radius: Theme.radiusMd
            color: head.hovered ? Theme.alpha(Theme.text, 0.06) : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
            FocusRing { target: head }
        }
        contentItem: Item {
            Label { x: Theme.space2; anchors.verticalCenter: parent.verticalCenter; text: root.title; textStyle: root.open ? "label" : "body" }
            Label {
                anchors.right: chevron.left
                anchors.rightMargin: Theme.space2
                anchors.verticalCenter: parent.verticalCenter
                text: root.summary
                textStyle: "caption"
                color: Theme.textMuted
                opacity: root.open ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
            }
            Icon {
                id: chevron
                anchors.right: parent.right
                anchors.rightMargin: Theme.space2
                anchors.verticalCenter: parent.verticalCenter
                name: "chevron-right"
                rotation: root.open ? 90 : 0
                Behavior on rotation { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
        }
    }
    // Only what opens is clipped: the focus ring stands outside the head
    Item {
        y: head.height
        width: parent.width
        height: root.height - head.height
        clip: true
        visible: root.open || height > 0

        Column {
            id: body
            width: parent.width
        }
    }
}
