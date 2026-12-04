// Keys as small chips, written as on the cheat sheet: KeyCaps { keys: "Super Shift Return" }
// strike() presses them one after the other, as fingers do, the last one longest.
import QtQuick

Row {
    id: root

    property string keys
    property color ink: Theme.textMuted
    signal struck()

    function strike() { if (!Theme.reducedMotion) root.struck() }

    spacing: Theme.space1

    Repeater {
        model: root.keys === "" ? [] : root.keys.split(" ")
        Rectangle {
            id: cap
            required property string modelData
            required property int index
            property real down: 0
            implicitWidth: Math.max(Theme.mark, k.implicitWidth + 2 * Theme.space1)
            implicitHeight: Theme.mark
            radius: Theme.radiusSm
            color: Theme.alpha(Theme.text, 0.1 * down)
            border.width: Theme.lineHair
            border.color: down > 0.5 ? Theme.borderStrong : Theme.border
            transform: Translate { y: cap.down }
            Label { id: k; anchors.centerIn: parent; text: cap.modelData; textStyle: "micro"; color: cap.down > 0.5 ? Theme.text : root.ink }

            SequentialAnimation {
                id: stroke
                PauseAnimation { duration: cap.index * 2 * Theme.stagger }
                NumberAnimation { target: cap; property: "down"; to: 1; duration: Theme.durInstant; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                PauseAnimation { duration: (root.keys.split(" ").length - 1 - cap.index) * 2 * Theme.stagger + Theme.durFast }
                NumberAnimation { target: cap; property: "down"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring }
            }
            Connections {
                target: root
                function onStruck() { stroke.restart() }
            }
        }
    }
}
