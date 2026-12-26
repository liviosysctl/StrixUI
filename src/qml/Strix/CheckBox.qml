// One of several independent choices, or something to be done: a ring that fills like the moon.
//   CheckBox { text: "Water the plants"; mark: "drawn" }     // a square goes and the check is drawn
//   CheckBox { text: "Buy bread"; mark: "folded" }           // the line of the square folds into the check
import QtQuick
import QtQuick.Templates as T

T.CheckBox {
    id: control

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    /// Another, larger mark: "drawn" (CheckDrawn) or "folded" (CheckFolded)
    property string mark: ""
    readonly property string drawing: ({ drawn: "CheckDrawn.qml", folded: "CheckFolded.qml" })[mark] || ""
    readonly property int side: drawing === "" ? Theme.mark : Theme.mark + Theme.space2

    // The text already leaves room for the indicator at its left (leftPadding of contentItem)
    implicitWidth: text !== "" ? implicitContentWidth : implicitIndicatorWidth
    implicitHeight: side
    spacing: drawing === "" ? Theme.space2 : Theme.space3
    padding: 0
    hoverEnabled: true
    opacity: enabled ? 1 : Theme.dimDisabled

    indicator: Item {
        implicitWidth: control.side
        implicitHeight: control.side
        y: (control.height - height) / 2
        Loader {
            anchors.fill: parent
            readonly property string file: control.drawing
            onFileChanged: file ? setSource(file, { control: control }) : source = ""
        }
        Phase {
            visible: control.drawing === ""
            anchors.fill: parent
            ring: Theme.alpha(Theme.text, control.hovered ? 0.8 : 0.45)
            ink: control.checked ? LightFall.glow : Theme.light
            halo: Theme.accentText
            glow: 0.5
            // Under the pointer it begins
            full: control.checked ? 1 : control.down ? 0.5 : control.hovered ? 0.22 : 0
            Behavior on full { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
        Icon {
            visible: control.drawing === ""
            anchors.centerIn: parent
            size: 13
            name: "check"
            tinted: false
            color: Theme.inkOnLight
            opacity: control.checked ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
        }
        FocusRing { target: control; targetRadius: control.drawing === "" ? Theme.mark / 2 : Theme.radiusSm }
    }

    contentItem: Label {
        leftPadding: control.indicator.width + control.spacing
        text: control.text
    }
}
