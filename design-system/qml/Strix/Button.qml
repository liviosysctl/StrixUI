// The one way to trigger an action. variant: "primary" at most once per view, "default" for the
// secondary action, "quiet" for cancel and dismiss, "danger" for actions that destroy data.
// It answers the pointer where it stands, and a press of it travels over its stage.
import QtQuick
import QtQuick.Templates as T

T.Button {
    id: control

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    property string variant: "default"
    /// A short piece runs along the bottom edge. Keep the label, change its wording ("Checking").
    property bool loading: false
    property string iconName: ""

    readonly property bool primary: variant === "primary"
    readonly property bool quiet: variant === "quiet"
    readonly property bool danger: variant === "danger"
    readonly property color ink: primary ? Theme.inkOnAccent : danger ? Theme.error : quiet && !hovered ? Theme.textMuted : Theme.text

    implicitHeight: Theme.control
    implicitWidth: Math.max(implicitHeight, implicitContentWidth + leftPadding + rightPadding)
    leftPadding: Theme.space3
    rightPadding: leftPadding
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    scale: down ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: control.down ? Theme.durInstant : Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    transform: Translate { y: control.down ? 1 : 0 }

    // The icon and the label sit in the middle of a button that is wider than they are
    contentItem: Item {
        id: box
        readonly property real beside: icon.visible ? icon.width + (label.visible ? content.spacing : 0) : 0
        implicitWidth: beside + (label.visible ? label.implicitWidth : 0)
        implicitHeight: content.implicitHeight

        Row {
            id: content
            anchors.centerIn: parent
            spacing: Theme.space2
            Icon {
                id: icon
                visible: control.iconName !== ""
                name: control.iconName
                color: control.ink
                hovered: control.hovered
                tinted: !control.primary
                anchors.verticalCenter: parent.verticalCenter
            }
            Label {
                id: label
                visible: control.text !== ""
                width: Math.min(implicitWidth, box.width - box.beside)
                text: control.text
                color: control.ink
                textStyle: "label"
                elide: Text.ElideRight
                anchors.verticalCenter: parent.verticalCenter
                Behavior on color { ColorAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
        }
    }

    background: Rectangle {
        radius: Theme.radiusMd
        color: control.primary ? (control.down ? Theme.accentPressed : control.hovered ? Theme.accentHover : Theme.accent)
             : control.danger ? (control.hovered ? Theme.accentSoft : "transparent")
             : control.quiet ? "transparent"
             : control.hovered ? Theme.surfaceRaised : "transparent"
        border.width: Theme.lineHair
        border.color: control.primary ? color
                    : control.quiet ? "transparent"
                    : control.danger ? Theme.error
                    : control.hovered ? Theme.textMuted : Theme.borderStrong
        Behavior on color { ColorAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on border.color { ColorAnimation { duration: Theme.durFast } }

        // Clipped on its own: the focus ring stands outside the button
        Item {
            anchors.fill: parent
            clip: true
            visible: control.loading

            Rectangle {
                // Under reduced motion it stands in the middle: that it waits is still to be seen
                x: Theme.reducedMotion ? (parent.width - width) / 2 : (5.7 * way - 1.1) * width
                /// How far along it is: a share, so a button that is made loading runs from the start
                property real way: 0
                y: parent.height - 1
                width: parent.width * 0.28
                height: 1
                color: control.ink
                NumberAnimation on way {
                    running: control.loading && !Theme.reducedMotion
                    loops: Animation.Infinite
                    from: 0
                    to: 1
                    duration: Theme.durLoop
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.easeInOut
                }
            }
        }

        FocusRing { target: control }
    }
}
