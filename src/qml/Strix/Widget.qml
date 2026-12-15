// One widget of the desktop: a plate with a head (a chevron, its title and, in a few words, what
// it holds) and whatever stands in it. A press on the head folds it to the head alone, and the
// words of the head then say what is hidden. On a WidgetGrid it covers whole cells; while the grid
// is arranged its body is still, so a drag moves the widget and nothing in it.
//   Widget { title: "To-dos"; summary: "1 of 3"; Column { CheckBox { text: "Renew the certificate" } } }
import QtQuick
import QtQuick.Templates as T

Surface {
    id: root

    property string title
    /// What it holds, in a few words: shown at the right of the head
    property string summary
    property bool folded: false
    /// The grid it stands on is being arranged
    property bool arranging: false
    default property alias body: body.data
    /// Height of the head with its padding: what a folded widget takes
    readonly property int headHeight: Theme.control + 2 * Theme.space2

    implicitWidth: 4 * Theme.gridCell + 3 * Theme.space2
    implicitHeight: folded ? headHeight : headHeight + body.childrenRect.height + Theme.space3
    borderColor: arranging ? Theme.alpha(Theme.accent, 0.6) : Theme.glassEdge

    T.AbstractButton {
        id: head
        x: Theme.space2
        y: Theme.space2
        width: parent.width - 2 * Theme.space2
        height: Theme.control
        enabled: !root.arranging
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        onClicked: root.folded = !root.folded
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        background: Rectangle {
            radius: Theme.radiusMd
            color: head.hovered ? Theme.alpha(Theme.text, 0.06) : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
            FocusRing { target: head }
        }
        contentItem: Item {
            Icon {
                id: chevron
                x: Theme.space2
                anchors.verticalCenter: parent.verticalCenter
                name: "chevron-down"
                rotation: root.folded ? -90 : 0
                Behavior on rotation { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
            Label {
                anchors.left: chevron.right
                anchors.leftMargin: Theme.space2
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                textStyle: "heading"
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Theme.space2
                anchors.verticalCenter: parent.verticalCenter
                text: root.summary
                textStyle: "caption"
                color: Theme.textMuted
                // While the grid is arranged the cross of the grid stands here
                visible: !root.arranging
            }
        }
    }

    Item {
        id: body
        x: Theme.space4
        y: root.headHeight
        width: parent.width - 2 * Theme.space4
        height: Math.max(0, parent.height - root.headHeight - Theme.space3)
        clip: true
        enabled: !root.arranging
        opacity: root.folded ? 0 : root.arranging ? 0.5 : 1
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }
}
