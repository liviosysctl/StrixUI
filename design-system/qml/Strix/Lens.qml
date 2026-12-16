// The lens on the wallpaper: inside the circle the plate is brighter, around it runs a hair line.
// It is the status line of the desktop and its voice. At rest it only shows the picture. `value`
// from 0 to 1 draws a running job on its edge (an update, a timer, the volume). `mode` shows the
// assistant: listen, think, speak, with `level` for how loud it is just now. `offline` dashes the
// edge. The colour of the theme comes only while something runs, and the words under it only then.
// It stands in the item the wallpaper fills, in the middle or where the plate puts it:
//   Wallpaper { id: wall; anchors.fill: parent }
//   Lens { area: wall; value: update.progress; title: "Updating"; text: "7 of 14 packages" }
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: root

    /// The item the wallpaper fills; the lens shows the part of the plate under itself
    property Item area: parent
    property url source: Theme.wallpaper()
    /// A running job from 0 to 1 on the edge; below 0 for none
    property real value: -1
    /// The colour of the job: the accent, or the text colour for a value that is only shown
    property color valueColor: Theme.accent
    /// rest, listen, think or speak
    property string mode: "rest"
    /// How loud the voice is just now, 0 to 1, while it speaks
    property real level: 0
    property bool offline: false
    /// Under the lens while something runs: who or what, and what it says
    property string title
    property string text
    readonly property bool busy: value >= 0 || mode !== "rest"
    /// Where the lens stands in `area`: its middle, or the place the plate names (Theme.lensFollows)
    readonly property point place: {
        const p = Theme.aboutPlate
        const f = Theme.lensFollows && p ? p.lens : [0.5, 0.5]
        return area ? Qt.point(f[0] * area.width, f[1] * area.height) : Qt.point(0, 0)
    }

    width: Theme.lens
    height: Theme.lens
    x: place.x - width / 2
    y: place.y - height / 2
    Behavior on x { NumberAnimation { duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }
    Behavior on y { NumberAnimation { duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

    // The plate under the lens once more, to be drawn brighter
    Item {
        id: under
        anchors.fill: parent
        clip: true
        visible: false
        layer.enabled: true
        Image {
            x: -root.x
            y: -root.y
            width: root.area ? root.area.width : 0
            height: root.area ? root.area.height : 0
            source: root.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
        }
    }
    Rectangle { id: disc; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true }
    MultiEffect {
        anchors.fill: parent
        source: under
        // Brighter by lens-light, then lens-contrast more contrast around the middle grey
        contrast: (1 + Theme.lensLight) * (1 + Theme.lensContrast) - 1
        brightness: 0.5 * (contrast - Theme.lensContrast)
        // The grain of the print is smoothed a little under the glass, or brighter would mean noisier
        blurEnabled: true
        blur: 0.2
        blurMax: 8
        // The disc ends at the hair line: no blurred rim around it
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: disc
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }

    // The edge: a hair line at rest, dashed while offline, the accent and wider while it speaks
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.mode === "speak" ? Theme.accent : Theme.alpha(Theme.text, 0.45)
            strokeWidth: root.mode === "speak" ? 1.5 + 4 * root.level : 1.25
            strokeStyle: root.offline ? ShapePath.DashLine : ShapePath.SolidLine
            dashPattern: [3, 5]
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: root.width / 2; radiusY: root.height / 2; startAngle: 0; sweepAngle: 360 }
        }
        // The job, from the top clockwise
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.value >= 0 ? root.valueColor : "transparent"
            strokeWidth: 4
            capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: root.width / 2; radiusY: root.height / 2; startAngle: -90; sweepAngle: 360 * Math.max(0.004, Math.min(1, root.value)) }
        }
    }

    // Listening: short strokes around the edge that move with the voice it hears
    Item {
        id: ears
        anchors.centerIn: parent
        visible: root.mode === "listen"
        property real phase: 0
        NumberAnimation on phase { from: 0; to: 1000; duration: 1000000; loops: Animation.Infinite; running: ears.visible && !Theme.reducedMotion }
        Repeater {
            model: ears.visible ? 72 : 0
            Rectangle {
                required property int index
                readonly property real heard: Math.abs(Math.sin(index * 0.7 + ears.phase * 7) * Math.sin(index * 0.23 - ears.phase * 3) + 0.3 * Math.sin(index * 1.9 + ears.phase * 11))
                width: 2
                height: 3 + 20 * Math.min(1, heard)
                radius: 1
                color: Theme.accent
                x: -1
                y: -(root.width / 2 + 9 + height)
                transformOrigin: Item.Bottom
                transform: Rotation { origin.x: 1; origin.y: root.width / 2 + 9 + height; angle: index * 5 }
            }
        }
    }

    // Thinking: three arcs that turn around the lens
    Shape {
        anchors.centerIn: parent
        width: root.width + 20
        height: width
        visible: root.mode === "think"
        preferredRendererType: Shape.CurveRenderer
        RotationAnimation on rotation { from: 0; to: 360; duration: 1600; loops: Animation.Infinite; running: root.mode === "think" && !Theme.reducedMotion }
        ShapePath { fillColor: "transparent"; strokeColor: Theme.accent; strokeWidth: 4; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: root.width / 2 + 10; centerY: root.width / 2 + 10; radiusX: root.width / 2 + 10; radiusY: root.width / 2 + 10; startAngle: 0; sweepAngle: 40 } }
        ShapePath { fillColor: "transparent"; strokeColor: Theme.accent; strokeWidth: 4; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: root.width / 2 + 10; centerY: root.width / 2 + 10; radiusX: root.width / 2 + 10; radiusY: root.width / 2 + 10; startAngle: 120; sweepAngle: 40 } }
        ShapePath { fillColor: "transparent"; strokeColor: Theme.accent; strokeWidth: 4; capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: root.width / 2 + 10; centerY: root.width / 2 + 10; radiusX: root.width / 2 + 10; radiusY: root.width / 2 + 10; startAngle: 240; sweepAngle: 40 } }
    }

    // The words under the lens, only while it has something to say
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: Theme.space5
        width: root.width + 2 * Theme.space7
        spacing: Theme.space1
        opacity: root.busy && (root.title !== "" || root.text !== "") ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
        Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.title; textStyle: "caption"; color: Theme.textMuted; style: Text.Raised; styleColor: Theme.alpha(Theme.background, 0.8) }
        Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.text; textStyle: "subtitle"; wrapMode: Text.WordWrap; style: Text.Raised; styleColor: Theme.alpha(Theme.background, 0.8) }
    }
}
