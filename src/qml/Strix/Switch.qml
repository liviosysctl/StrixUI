// On or off, effective at once. A small moon crosses the track: new at the left, full at the right.
import QtQuick
import QtQuick.Templates as T

T.Switch {
    id: control

    readonly property int trackWidth: 46
    readonly property int trackHeight: 26
    /// Between the moon and the edge of the track
    readonly property int rim: Theme.space1

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    // The text already leaves room for the indicator at its left (leftPadding of contentItem)
    implicitWidth: text !== "" ? implicitContentWidth : implicitIndicatorWidth
    implicitHeight: trackHeight
    spacing: Theme.space2
    padding: 0
    hoverEnabled: true
    opacity: enabled ? 1 : Theme.dimDisabled

    indicator: Rectangle {
        id: track
        implicitWidth: control.trackWidth
        implicitHeight: control.trackHeight
        y: (control.height - height) / 2
        radius: height / 2
        color: Theme.alpha(Theme.text, control.hovered ? 0.09 : 0.06)
        border.width: Theme.lineHair
        border.color: Theme.mix(Theme.alpha(Theme.text, 0.16), Theme.alpha(Theme.light, 0.42), track.way)
        Behavior on color { ColorAnimation { duration: Theme.durFast } }

        /// How far the moon is on its way
        property real way: control.checked ? 1 : 0
        Behavior on way { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

        // Its light behind it
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            opacity: track.way
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.alpha(Theme.light, 0.03) }
                GradientStop { position: 1; color: Theme.alpha(Theme.light, 0.34) }
            }
        }
        Phase {
            width: parent.height - 2 * control.rim
            height: width
            x: control.rim + track.way * (parent.width - width - 2 * control.rim)
            // It climbs a little on its way
            y: control.rim - 1.5 * Math.sin(Math.PI * track.way)
            full: track.way
            glow: 0.9
            scale: control.down ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durFast } }
        }

        FocusRing { target: control; targetRadius: parent.radius }
    }

    contentItem: Label {
        leftPadding: control.indicator.width + control.spacing
        text: control.text
    }
}
