// After an effect From Uiverse.io by vinodjangid07 - https://uiverse.io/vinodjangid07/smart-emu-83
// MIT License, Copyright (c) vinodjangid07 (Vinod Jangid)
// Deletes something: a round button that says what it does only when it is meant. Under the pointer or with the
// keyboard on it, it grows wide and red, the bin sinks to its lower edge and the word comes down from above.
//   BinButton { text: "Delete"; onClicked: list.remove(row) }
// It grows to `wide` and pushes what stands beside it: give it room. What cannot be taken back is a HoldButton.
import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    property string iconName: "trash-2"
    /// Its width when it is open
    property int wide: Math.max(4 * Theme.control, Math.ceil(word.implicitWidth) + 2 * Theme.space6)

    /// 0 round, 1 open
    property real open: enabled && (hovered || visualFocus) ? 1 : 0
    Behavior on open { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    text: "Delete"
    implicitHeight: Theme.space7
    implicitWidth: implicitHeight + (wide - implicitHeight) * open
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    scale: down ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: control.down ? Theme.durInstant : Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    Accessible.role: Accessible.Button
    Accessible.name: text

    background: Raised {
        readonly property color red: control.down ? Theme.accentPressed : Theme.accent
        radius: height / 2
        near: Theme.mix(LightFall.clayNear, red, Math.min(1, 1.6 * control.open))
        far: Theme.mix(LightFall.clayFar, red, Math.min(1, 1.6 * control.open))
        FocusRing { target: control; targetRadius: parent.radius }
    }
    contentItem: Item {
        // The bin goes out at the lower edge, the word comes in at the upper one
        clip: true
        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            y: (parent.height - height) / 2 + 0.56 * 54 * control.open
            size: Theme.icon
            name: control.iconName
            tinted: false
            color: control.open > 0.5 ? Theme.inkOnAccent : Theme.text
            // One symbol, made larger: its line stays about as thick
            scale: 1 + 2 * control.open
            stroke: 1.5 - 0.8 * control.open
        }
        Label {
            id: word
            anchors.horizontalCenter: parent.horizontalCenter
            y: -height + (height + Theme.space1 + 2) * control.open
            scale: 0.3 + 0.7 * control.open
            visible: control.open > 0
            text: control.text
            textStyle: "label"
            color: Theme.inkOnAccent
        }
    }
}
