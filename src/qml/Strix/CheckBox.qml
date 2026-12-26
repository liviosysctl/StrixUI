// One of several independent choices, or something to be done: a ring that fills like the moon.
import QtQuick
import QtQuick.Templates as T

T.CheckBox {
    id: control

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    // The text already leaves room for the indicator at its left (leftPadding of contentItem)
    implicitWidth: text !== "" ? implicitContentWidth : implicitIndicatorWidth
    implicitHeight: Theme.mark
    spacing: Theme.space2
    padding: 0
    hoverEnabled: true
    opacity: enabled ? 1 : Theme.dimDisabled

    indicator: Item {
        implicitWidth: Theme.mark
        implicitHeight: Theme.mark
        y: (control.height - height) / 2
        Phase {
            anchors.fill: parent
            ring: Theme.alpha(Theme.text, control.hovered ? 0.8 : 0.45)
            glow: 0.5
            // Under the pointer it begins
            full: control.checked ? 1 : control.down ? 0.5 : control.hovered ? 0.22 : 0
            Behavior on full { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
        Icon {
            anchors.centerIn: parent
            size: 13
            name: "check"
            tinted: false
            color: Theme.inkOnLight
            opacity: control.checked ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
        }
        FocusRing { target: control; targetRadius: Theme.mark / 2 }
    }

    contentItem: Label {
        leftPadding: control.indicator.width + control.spacing
        text: control.text
    }
}
