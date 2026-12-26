// The one way to trigger an action. variant: "primary" at most once per view, "default" for the
// secondary action, "quiet" for cancel and dismiss, "danger" for actions that destroy data.
// It answers the pointer where it stands, and a press of it travels over its stage.
// For the one button of a page that may stand out there are ways to answer that are larger (`effect`, `raised`):
//   Button { text: "Sign in"; effect: "foot" }        // rises, and light opens along its foot
//   Button { text: "Connect"; effect: "orbit" }       // a frame of light swings around behind it
//   Button { text: "Take a picture"; effect: "brackets" }    // two brackets close to a frame
//   Button { text: "Pick up"; effect: "fill" }        // light runs into it from the left
//   Button { text: "Get started"; effect: "arrow" }   // the plate of its arrow grows over it
//   Button { text: "Good night"; effect: "stars" }    // the night comes up around it
//   Button { text: "Start"; raised: true }            // stands out of its plate, pressed it glows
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
    /// How it answers the pointer instead of the plain way: "foot", "orbit", "brackets", "fill", "arrow", "stars". It is
    /// larger then and has its own colours, so `variant` counts for nothing. Its light needs room around it
    property string effect: ""
    /// It stands out of the plate it lies on, and its shadow falls away from the sun or the moon
    property bool raised: false
    /// The drawing of its effect (ButtonFace), or null without one
    readonly property Item face: drawing.item

    readonly property bool primary: variant === "primary"
    readonly property bool quiet: variant === "quiet"
    readonly property bool danger: variant === "danger"
    readonly property color ink: primary ? Theme.inkOnLight : danger ? Theme.error : quiet && !hovered ? Theme.textMuted : Theme.text

    implicitHeight: face ? face.tall : Theme.control
    implicitWidth: Math.max(face ? face.least : 0, implicitHeight, implicitContentWidth + leftPadding + rightPadding)
    leftPadding: face ? face.before : Theme.space3
    rightPadding: face ? face.after : leftPadding
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    scale: down && !face ? 0.96 : 1
    Behavior on scale { NumberAnimation { duration: control.down ? Theme.durInstant : Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    transform: Translate { y: control.down && !control.face ? 1 : 0 }

    // The icon and the label sit in the middle of a button that is wider than they are
    contentItem: Item {
        id: box
        // A drawing of its own writes the words itself; these only say how wide they are
        opacity: control.face ? 0 : 1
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
                textStyle: control.face ? control.face.textStyle : "label"
                elide: Text.ElideRight
                anchors.verticalCenter: parent.verticalCenter
                Behavior on color { ColorAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
        }
    }

    background: Rectangle {
        radius: Theme.radiusMd
        color: control.face ? "transparent" : control.primary ? (control.down ? Theme.alpha(LightFall.glow, 0.8) : LightFall.glow)
             : control.danger ? (control.hovered ? Theme.alertSoft : "transparent")
             : control.quiet ? "transparent"
             : control.hovered ? Theme.fieldOver : Theme.fieldGround
        border.width: control.danger && !control.face ? Theme.lineHair : 0
        border.color: Theme.error
        Behavior on color { ColorAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

        // Under the pointer more of the light lies on it
        Lit { visible: !control.face && !control.primary && (!control.quiet || control.hovered); radius: parent.radius; dust: 0; lies: control.hovered ? 2.2 : 0.8; answers: false }
        // Made only where an effect is asked for
        Loader {
            id: drawing
            readonly property string file: ({ foot: "ButtonFoot.qml", orbit: "ButtonOrbit.qml", brackets: "ButtonBrackets.qml", fill: "ButtonFill.qml",
                                              arrow: "ButtonArrow.qml", stars: "ButtonStars.qml" })[control.effect] || (control.raised ? "ButtonRaised.qml" : "")
            anchors.fill: parent
            onFileChanged: file ? setSource(file, { control: control }) : source = ""
        }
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

        FocusRing { target: control; hovers: !control.face; targetRadius: control.face ? control.face.radius : Theme.radiusMd }
    }
}
