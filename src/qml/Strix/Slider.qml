// A value on a range, as strokes that are lit up to the value and rise around the hand (Ruler).
// valueText shows the value at the right ("62"); leave it empty for none.
import QtQuick
import QtQuick.Templates as T

T.Slider {
    id: control

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    property string iconName
    property string valueText: Math.round(value * (to > 1 ? 1 : 100)).toString()

    implicitWidth: 240
    implicitHeight: Theme.control
    leftPadding: iconName !== "" ? Theme.icon + Theme.space2 : 0
    rightPadding: valueText !== "" ? Theme.space7 + Theme.space3 : 0
    hoverEnabled: true
    opacity: enabled ? 1 : Theme.dimDisabled

    background: Item {
        Icon {
            visible: control.iconName !== ""
            name: control.iconName
            anchors.verticalCenter: parent.verticalCenter
        }
        Ruler {
            x: control.leftPadding
            y: (control.height - height) / 2
            width: control.availableWidth
            high: control.visualPosition
            swell: control.pressed ? 1 : control.hovered ? 0.45 : 0
            Behavior on swell { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
        Label {
            visible: control.valueText !== ""
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            textStyle: "caption"
            text: control.valueText
            horizontalAlignment: Text.AlignRight
        }
        FocusRing { target: control }
    }

    // Only where it is: the Ruler draws it
    handle: Item {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: (control.height - height) / 2
        width: Theme.space1
        height: Theme.icon
    }
}
