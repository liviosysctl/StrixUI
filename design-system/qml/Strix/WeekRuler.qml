// Work per week as fine strokes, the newest at the right: how much happened, and since when. The scale is that of
// the ear (each doubling is a step), so one week of three commits still shows beside one of three hundred.
//   WeekRuler { model: [0, 0, 4, 31, 12]; say: (index, count) => count + " commits" }
//   WeekRuler { model: weeks; raised: row.hovered }        // in a row: its strokes rise with the row
pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    /// One count per week, the oldest first
    property var model: []
    /// The count that fills the height
    property real most: 150
    /// What the pointer on a stroke is told; without it the strokes say nothing
    property var say: null
    /// The thing it stands in is under the pointer
    property bool raised: false
    /// From one stroke to the next
    property int pitch: 5

    /// The week under the pointer, -1 for none
    readonly property int near: over.hovered && say ? Math.max(0, Math.min(model.length - 1, Math.floor((over.point.position.x - strokes.x) / pitch))) : -1

    implicitWidth: Math.max(1, model.length * pitch)
    implicitHeight: 30

    HoverHandler { id: over }

    Item {
        id: strokes
        x: root.width - width
        width: root.model.length * root.pitch
        height: root.height
        Repeater {
            model: root.model
            Rectangle {
                required property int modelData
                required property int index
                readonly property real share: Math.min(1, Math.log2(1 + modelData) / Math.log2(1 + root.most))
                x: index * root.pitch + (root.pitch - width) / 2
                y: root.height - height
                width: Theme.lineBold
                height: modelData > 0 ? Math.round(Theme.space1 + 1 + (root.height * 0.88 - Theme.space1 - 1) * share) : Theme.space1 - 1
                radius: width / 2
                antialiasing: false
                color: index === root.near ? Theme.text : modelData > 0 ? Theme.alpha(Theme.mix(Theme.light, Theme.accentText, share), 0.5 + 0.5 * share) : Theme.alpha(Theme.text, 0.17)
                transform: Scale {
                    origin.y: height
                    yScale: root.raised && modelData > 0 ? 1.12 : 1
                    Behavior on yScale { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
                }
            }
        }
        ToolTip {
            x: (root.near + 0.5) * root.pitch - width / 2
            text: root.near >= 0 ? root.say(root.near, root.model[root.near]) : ""
            visible: root.near >= 0
        }
    }

    Accessible.role: Accessible.Graphic
    Accessible.name: model.reduce((a, b) => a + b, 0) + " in " + model.length + " weeks"
}
