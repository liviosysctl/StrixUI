// A control that shows only a symbol. Give it a ToolTip with its name.
// `raised` makes it a round key that stands out of its plate and glows while it is pressed.
// checkable + checked shows the pressed state in the light, and the cup ("coffee") steams. danger is for what ends or
// deletes something: at rest it is as quiet as the others, under the pointer and the keys it is red.
import QtQuick
import QtQuick.Templates as T

T.Button {
    id: control

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    property string iconName
    property bool danger: false
    /// A round key that stands out of the plate it lies on: its shadow falls away from the sun or the moon
    property bool raised: false

    implicitWidth: raised ? Theme.control + Theme.space2 : Theme.control
    implicitHeight: implicitWidth
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    scale: down ? 0.92 : 1
    Behavior on scale { NumberAnimation { duration: control.down ? Theme.durInstant : Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    contentItem: Item {
        Icon {
            anchors.centerIn: parent
            name: control.iconName
            active: control.checked
            hovered: control.hovered || control.visualFocus
            tinted: !control.raised
            color: control.raised && control.down ? Theme.inkOnLight : control.checked ? Theme.accentText : control.danger && (control.hovered || control.visualFocus) ? Theme.alertText : control.hovered ? Theme.text : Theme.textMuted
        }
    }

    background: Rectangle {
        radius: control.raised ? height / 2 : Theme.radiusMd
        color: control.hovered && !control.raised ? Theme.fieldOver : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
        Lit { visible: control.hovered && !control.raised; radius: parent.radius; dust: 0; lies: 1.6; answers: false }
        Loader {
            anchors.fill: parent
            active: control.raised
            sourceComponent: Raised {
                radius: height / 2
                over: control.hovered || control.visualFocus ? 1 : 0
                hot: control.down ? 1 : 0
                Behavior on over { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                Behavior on hot { NumberAnimation { duration: control.down ? Theme.durInstant : Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
        }
        FocusRing { target: control; targetRadius: parent.radius }
    }
}
