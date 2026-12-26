// A field with its label above and one line of help or error below.
// shape: "box" (default) or "line" (lock screen password). While it is typed into, its line takes
// the focus colour: a field needs no ring around it.
import QtQuick
import QtQuick.Templates as T

Column {
    id: root

    property string label
    property string help
    /// Set to show the field in error; the text replaces the help line.
    property string error
    property string shape: "box"
    property string iconName
    /// The height of the field and the text style of what is written in it
    property int size: Theme.control
    property string textStyle: "body"
    /// Drawn as a field; false where the plate it stands on is the field already (a search)
    property bool ruled: true
    /// A QML file that draws its ground instead of the plain one (FieldSoft); it is given the `field`
    property string ground: ""
    property alias text: field.text
    property alias placeholderText: field.placeholderText
    property alias echoMode: field.echoMode
    property alias field: field
    /// Extra items at the right inside the field, such as KeyCaps or an IconButton.
    default property alias trailing: tail.data

    signal accepted()

    /// Shake once, after a wrong password.
    function shake() { shakeAnim.restart() }

    width: 240
    spacing: Theme.space1
    opacity: enabled ? 1 : Theme.dimDisabled

    Label {
        visible: root.label !== ""
        text: root.label
        textStyle: "label"
    }

    Rectangle {
        id: box
        width: parent.width
        height: root.size
        radius: root.shape === "line" ? 0 : Theme.radiusMd
        // Raised a little from the plate; with the keyboard in it more of the light lies on it
        color: root.shape === "line" || !root.ruled || root.ground !== "" ? "transparent" : field.activeFocus ? Theme.fieldOver : Theme.fieldGround
        border.width: root.shape !== "line" && root.error !== "" ? Theme.lineHair : 0
        border.color: Theme.error

        Lit { visible: root.shape !== "line" && root.ruled && root.ground === ""; radius: parent.radius; dust: field.activeFocus ? 1.5 : 0; lies: field.activeFocus ? 1.2 : 0.4; answers: false; ink: field.activeFocus ? LightFall.glow : Theme.light }
        Loader {
            anchors.fill: parent
            readonly property string file: root.ground
            onFileChanged: file ? setSource(file, { field: field }) : source = ""
        }
        HoverHandler { id: hover }

        // the line style: only the bottom edge; focus draws a second line out from the middle
        Rectangle {
            visible: root.shape === "line" && root.ruled
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: Theme.lineHair
            color: hover.hovered ? Theme.textMuted : Theme.borderStrong
            Behavior on color { ColorAnimation { duration: Theme.durFast } }
            Rectangle {
                readonly property bool lit: field.activeFocus || root.error !== ""
                anchors.horizontalCenter: parent.horizontalCenter
                width: lit ? parent.width : 0
                height: lit ? Theme.lineBold : Theme.lineHair
                anchors.bottom: parent.bottom
                color: root.error !== "" ? Theme.error : Theme.focus
                Behavior on width { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
            }
        }

        Row {
            id: inside
            anchors.fill: parent
            anchors.leftMargin: root.shape === "line" || !root.ruled ? 0 : Theme.space3
            anchors.rightMargin: anchors.leftMargin
            spacing: Theme.space2

            Icon {
                visible: root.iconName !== ""
                name: root.iconName
                anchors.verticalCenter: parent.verticalCenter
            }

            T.TextField {
                id: field
                width: inside.width - (root.iconName !== "" ? Theme.icon + inside.spacing : 0) - (tail.width > 0 ? tail.width + inside.spacing : 0)
                height: parent.height
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.text
                placeholderTextColor: Theme.textFaint
                selectionColor: Theme.alpha(Theme.accentText, 0.3)
                selectedTextColor: Theme.text
                font.family: Theme.styles[root.textStyle].family
                font.weight: Theme.styles[root.textStyle].weight
                font.pixelSize: Theme.styles[root.textStyle].pixelSize
                font.letterSpacing: root.textStyle !== "body" ? 0.4 : echoMode === TextInput.Password && length > 0 ? 3.6 : 0
                passwordCharacter: "•"
                padding: 0
                cursorDelegate: Rectangle { width: root.textStyle === "body" ? 1 : 2; color: Theme.accentText; visible: field.cursorVisible }
                onAccepted: root.accepted()
                background: Label {
                    visible: !field.length && !field.preeditText
                    height: field.height
                    text: field.placeholderText
                    textStyle: root.textStyle
                    color: Theme.textFaint
                    elide: Text.ElideRight
                }
            }

            Row {
                id: tail
                spacing: Theme.space1
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        transform: Translate { id: shift }
        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shift; property: "x"; to: -6; duration: Theme.durSlow * 0.2 }
            NumberAnimation { target: shift; property: "x"; to: 5; duration: Theme.durSlow * 0.2 }
            NumberAnimation { target: shift; property: "x"; to: -3; duration: Theme.durSlow * 0.2 }
            NumberAnimation { target: shift; property: "x"; to: 2; duration: Theme.durSlow * 0.2 }
            NumberAnimation { target: shift; property: "x"; to: 0; duration: Theme.durSlow * 0.2 }
        }
    }

    Label {
        visible: root.help !== "" || root.error !== ""
        width: parent.width
        text: root.error !== "" ? root.error : root.help
        textStyle: "caption"
        color: root.error !== "" ? Theme.error : Theme.textMuted
        wrapMode: Text.WordWrap
    }
}
