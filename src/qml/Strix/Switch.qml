// On or off, effective at once. A small moon crosses the track: new at the left, full at the right.
//   Switch { text: "Night light"; look: "bar" }      // a stroke of light instead, that turns once on its way
import QtQuick
import QtQuick.Templates as T

T.Switch {
    id: control

    /// "bar": a larger track with a stroke of light that rolls across it (SwitchBar)
    property string look: ""
    readonly property bool plain: look !== "bar"

    readonly property int trackWidth: plain ? 46 : Theme.control + Theme.space5
    readonly property int trackHeight: plain ? 26 : Theme.space5 + Theme.space2
    /// Between the moon and the edge of the track
    readonly property int rim: Theme.space1

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    // The text already leaves room for the indicator at its left (leftPadding of contentItem)
    implicitWidth: text !== "" ? implicitContentWidth : implicitIndicatorWidth
    implicitHeight: trackHeight
    spacing: plain ? Theme.space2 : Theme.space3
    padding: 0
    hoverEnabled: true
    opacity: enabled ? 1 : Theme.dimDisabled

    indicator: Rectangle {
        id: track
        implicitWidth: control.trackWidth
        implicitHeight: control.trackHeight
        y: (control.height - height) / 2
        radius: control.plain ? height / 2 : Theme.radiusMd
        color: !control.plain ? "transparent" : Theme.alpha(Theme.text, control.hovered ? 0.09 : 0.06)
        border.width: control.plain ? Theme.lineHair : 0
        border.color: Theme.mix(Theme.alpha(Theme.text, 0.16), Theme.alpha(Theme.accentText, 0.5), track.way)
        Behavior on color { ColorAnimation { duration: Theme.durFast } }

        /// How far the moon is on its way
        property real way: control.checked ? 1 : 0
        Behavior on way { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

        Loader {
            anchors.fill: parent
            readonly property string file: control.plain ? "" : "SwitchBar.qml"
            onFileChanged: file ? setSource(file, { control: control }) : source = ""
        }

        // Its light behind it
        Rectangle {
            visible: control.plain
            anchors.fill: parent
            radius: parent.radius
            opacity: track.way
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.alpha(Theme.accent, 0.04) }
                GradientStop { position: 1; color: Theme.alpha(Theme.accentText, 0.36) }
            }
        }
        Phase {
            visible: control.plain
            width: parent.height - 2 * control.rim
            height: width
            x: control.rim + track.way * (parent.width - width - 2 * control.rim)
            // It climbs a little on its way
            y: control.rim - 1.5 * Math.sin(Math.PI * track.way)
            full: track.way
            ink: LightFall.glow
            halo: Theme.accentText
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
