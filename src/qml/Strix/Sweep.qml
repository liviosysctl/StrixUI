// Waiting for content: its places stand there at once, and one light runs over all of them. Put it where the
// list will be, in the height of its rows, and let the rows come with an Entrance.
//   Sweep { width: 520; visible: docs.loading; rows: 4 }
//   Sweep { rows: 6; row: Theme.control; lengths: [0.5, 0.3]; detail: 0 }
// For a task that has an end and says how far it is: ProgressBar.
import QtQuick

Item {
    id: root

    property int rows: 4
    /// The height of a row
    property int row: Theme.control + Theme.space3
    /// How long the bars are, as shares of the width; they repeat
    property var lengths: [0.38, 0.52, 0.30, 0.45]
    /// The bar at the right end of a row, 0 for none
    property real detail: 0.12
    /// The line between two rows
    property bool lines: true

    /// How far the light is on its way. Under reduced motion it stands in the middle
    property real way: 0.5
    NumberAnimation on way {
        running: root.visible && !Theme.reducedMotion
        loops: Animation.Infinite
        from: 0; to: 1
        duration: Theme.durLoop
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Theme.easeInOut
    }
    /// How much later it reaches the next row, in pixels, and where it is in the first one. It begins
    /// before the first bar and ends after the last
    readonly property real lag: Theme.space5
    readonly property real light: -4 * lag + way * (width + 8 * lag + rows * lag)

    implicitWidth: 480
    implicitHeight: rows * row

    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    component Bar: ShaderEffect {
        required property int line
        anchors.verticalCenter: parent.verticalCenter
        height: Theme.space3
        property size size: Qt.size(width, height)
        property real radius: Theme.space1
        property real at: root.light - line * root.lag - x
        property color dim: Theme.alpha(Theme.text, 0.13)
        property color ink: Theme.light
        fragmentShader: Qt.resolvedUrl("sweep.frag.qsb")
    }

    Repeater {
        model: root.rows
        Item {
            id: place
            required property int index
            y: index * root.row
            width: root.width
            height: root.row
            Rectangle { visible: root.lines && place.index > 0; width: parent.width; height: Theme.lineHair; color: Theme.rowLine }
            Bar { x: Theme.space1; width: root.width * root.lengths[place.index % root.lengths.length]; line: place.index }
            Bar { visible: root.detail > 0; x: root.width - width - Theme.space1; width: root.width * root.detail; line: place.index }
        }
    }
}
