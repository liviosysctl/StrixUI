// One row to pick from: app finder results, clipboard history, networks, devices.
// The selected row lies in the light, and its symbol has the colour of the picture.
import QtQuick
import QtQuick.Templates as T

T.ItemDelegate {
    id: control

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    property string iconName
    /// Small text at the right: a size, a time, a state.
    property string detail
    /// A symbol at the right end, after the detail: the way in (chevron-right)
    property string ending
    /// Something is being done with it (it connects): the light goes through cells in the place of its symbol
    property bool busy: false
    property bool selected: highlighted
    /// The selected look comes from a Glide that moves between the rows
    property bool glide: false

    implicitWidth: 320
    implicitHeight: Theme.control
    leftPadding: Theme.space2
    rightPadding: Theme.space2
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled

    contentItem: Row {
        spacing: Theme.space2
        Icon {
            visible: control.iconName !== "" && !control.busy
            name: control.iconName
            color: control.selected ? Theme.accentText : control.hovered ? Theme.text : Theme.textMuted
            hovered: control.hovered
            anchors.verticalCenter: parent.verticalCenter
        }
        Loader {
            active: control.busy
            visible: active
            anchors.verticalCenter: parent.verticalCenter
            sourceComponent: WaitCells { width: Theme.icon }
        }
        Label {
            width: parent.width - (control.iconName !== "" || control.busy ? Theme.icon + parent.spacing : 0) - (d.visible ? d.implicitWidth + parent.spacing : 0) - (control.ending !== "" ? Theme.icon + parent.spacing : 0)
            text: control.text
            color: control.selected || control.hovered ? Theme.text : Theme.textMuted
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
        }
        Label {
            id: d
            visible: control.detail !== ""
            text: control.detail
            textStyle: "caption"
            color: control.selected ? Theme.text : Theme.textFaint
            anchors.verticalCenter: parent.verticalCenter
        }
        Icon {
            visible: control.ending !== ""
            name: control.ending
            color: control.selected || control.hovered ? Theme.text : Theme.textFaint
            hovered: control.hovered
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    background: Rectangle {
        radius: Theme.radiusMd
        color: control.hovered && !(control.glide && control.selected) || control.selected && !control.glide ? (control.selected ? Theme.chosen : Theme.rowOver) : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
        // A press nearby runs past it
        Echo { radius: parent.radius }

        Lit { visible: control.selected && !control.glide; radius: Theme.radiusMd; lies: 1.7; dust: 1.4; answers: false; ink: LightFall.glow }
        FocusRing { target: control }
    }
}
