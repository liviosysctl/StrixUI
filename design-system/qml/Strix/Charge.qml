// A battery drawn in lines: its body and cap as hair lines, the charge inside as engraved strokes
// (Hatch). Below a fifth it turns to the warning colour, below a tenth to the error colour; while it
// charges a bolt stands on it and it keeps the text colour. Without a battery it is not shown:
// the owner says "On power" in words.
//   Charge { width: 120; height: 52; value: 0.76; charging: true }
import QtQuick

Item {
    id: root

    property real value: 0
    property bool charging: false

    readonly property color ink: charging ? Theme.text : value < 0.1 ? Theme.error : value < 0.2 ? Theme.warning : Theme.text
    readonly property real cap: Math.max(4, Math.round(height * 0.08))

    implicitWidth: 120
    implicitHeight: 52

    Rectangle {
        id: body
        width: root.width - root.cap - 2
        height: root.height
        radius: Math.min(Theme.radiusMd + 2, height / 4)
        color: "transparent"
        border.width: 1.5
        border.color: Theme.alpha(root.ink, 0.75)
        Behavior on border.color { ColorAnimation { duration: Theme.durBase } }
    }
    Rectangle {
        x: body.width + 2
        width: root.cap
        height: Math.round(root.height * 0.38)
        anchors.verticalCenter: body.verticalCenter
        radius: width / 2
        color: Theme.alpha(root.ink, 0.75)
    }
    Hatch {
        id: hatch
        x: 5
        y: 5
        width: body.width - 10
        height: body.height - 10
        value: root.value
        color: root.ink
        pitch: Math.max(4, Math.round(root.height / 9))
    }

    // The bolt stands on a little ground of the plate, so the strokes do not run through it
    Rectangle {
        visible: root.charging
        anchors.centerIn: body
        width: bolt.size + 2 * Theme.space2
        height: width
        radius: width / 2
        color: Theme.surface
        border.width: Theme.lineHair
        border.color: Theme.alpha(Theme.text, 0.3)
        Icon {
            id: bolt
            anchors.centerIn: parent
            name: "zap"
            size: Math.max(Theme.icon, Math.round(root.height * 0.34))
            color: Theme.text
            stroke: 1.5
        }
    }
}
