// The one plate of the system: the dark sheet the frame around the picture is cut from, the corners of
// every plate, the light of the sky on its edge (Lit) and a shadow. Widgets, panels, dialogs and menus
// stand on it.
// A plate that holds its content with padding rounds by radius-lg. One that holds controls near its
// edge names that distance as `inset`: its corners then round by radius-md plus the inset and run
// parallel to the corners of the controls inside. The small floating plates (pop) round like a control.
// A panel that grows out of the frame is one piece with it: at the corner that joins the bar
// (squareTopLeft, squareTopRight, or `hangs` for both) the edge runs on into the bar in a bend, and it
// has neither a shadow nor a lit edge there.
// A panel is a stage of its own (`stage`): what stands on it answers the pointer and a press that
// runs across it. engrave(x, y) cuts it in from there as it opens (motion.md).
//   Surface { elevation: "pop"; ... }
//   Surface { inset: Theme.space2; ListRow { x: Theme.space2; y: Theme.space2 } }
//   Surface { stage: true; Connections { target: presence; function onOpenChanged() { panel.engrave(0, 0) } } }
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: root

    /// none, pop (the top bar, tooltips), window, panel (panels, dialogs)
    property string elevation: "panel"
    /// How far the controls inside stand from the edge, where they come close to it
    property real inset: 0
    property real radius: inset > 0 || elevation === "pop" ? Theme.radiusMd + inset : Theme.radiusLg
    /// A top corner that joins another plate stays square: a panel under the plate of the top bar
    property bool squareTopLeft: false
    property bool squareTopRight: false
    /// A bottom corner that a panel hangs from stays square: the plate of the top bar over its panel
    property bool squareBottomLeft: false
    property bool squareBottomRight: false
    /// It hangs from the bar with both sides free: both upper corners run into the bar
    property bool hangs: false
    /// Its colour: a control with a plate of its own raises it under the pointer
    property color tint: Theme.surface
    property color borderColor: Theme.glassEdge
    default property alias content: inner.data
    /// What stands on it answers the pointer and presses (Stage)
    property bool stage: false
    /// The stage it holds, for a wave from outside: panel.waves.waveFrom(button, "pulse")
    readonly property alias waves: inner
    /// The engraving runs: it is cut in
    readonly property bool cutting: !!cutter.item && cutter.item.running

    /// Cut in from x, y like an engraving, as a panel opens; from its middle without them
    function engrave(x, y) {
        if (Theme.reducedMotion || !Theme.engraving) return
        cutter.active = true
        cutter.item.play(x, y)
    }
    /// The same from a share of its size: engraveFrom(0.5, 0) cuts in from the middle of the top
    function engraveFrom(fx, fy) {
        if (Theme.reducedMotion || !Theme.engraving) return
        cutter.active = true
        cutter.item.playFrom(fx, fy)
    }

    layer.enabled: root.cutting
    layer.effect: cutter.item ? cutter.item.effect : null

    readonly property var shadows: ({ pop: [3, 10, 0.5], window: [8, 22, 0.5], panel: [14, 36, 0.6] })
    readonly property var sh: joined ? null : shadows[elevation]

    // Which side of the frame a panel grows out of
    readonly property bool fromTop: elevation === "panel" && hangs
    readonly property bool fromRight: elevation === "panel" && !hangs && squareTopRight
    readonly property bool fromLeft: elevation === "panel" && !hangs && squareTopLeft && !squareTopRight
    readonly property bool joined: fromTop || fromRight || fromLeft
    /// The bend into the frame, and how far the panel lies on the side of the frame
    readonly property int bend: 18
    readonly property int lap: Theme.space1

    Rectangle {
        id: ground
        anchors.fill: parent
        radius: root.radius
        topLeftRadius: root.squareTopLeft || root.fromRight || root.fromTop ? 0 : root.radius
        topRightRadius: root.squareTopRight || root.fromLeft || root.fromTop ? 0 : root.radius
        bottomLeftRadius: root.squareBottomLeft || root.fromLeft ? 0 : root.radius
        bottomRightRadius: root.squareBottomRight || root.fromRight ? 0 : root.radius
        border.width: Theme.lineHair
        border.color: root.borderColor
        color: Theme.smoke(root.tint)
        layer.enabled: !!root.sh
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, root.sh ? root.sh[2] : 0)
            shadowVerticalOffset: root.sh ? root.sh[0] : 0
            blurMax: 64
            shadowBlur: root.sh ? root.sh[1] / 64 : 0
        }
    }

    // The light on it; where it joins the frame it has no edge
    Lit {
        corners: Qt.vector4d(ground.topLeftRadius, ground.topRightRadius, ground.bottomRightRadius, ground.bottomLeftRadius)
        open: Qt.vector4d(root.fromLeft ? 0 : 1, root.joined ? 0 : 1, root.fromRight ? 0 : 1, 1)
        // Its own stage, or the one it stands on
        holds: root.stage ? inner : null
    }

    // Where a panel meets the frame the corner runs the other way, as if both were cut from one piece.
    // Drawn for the left side; `turned` for the right one
    component Bend: Shape {
        property bool turned: false
        width: root.bend
        height: root.bend
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { origin.x: root.bend / 2; xScale: turned ? -1 : 1 }
        ShapePath {
            fillColor: Theme.surface
            strokeColor: "transparent"
            startX: root.bend; startY: 0
            PathLine { x: 0; y: 0 }
            PathArc { x: root.bend; y: root.bend; radiusX: root.bend; radiusY: root.bend }
            PathLine { x: root.bend; y: 0 }
        }
    }
    // Beside the panel, under the bar
    Bend { visible: root.fromTop || root.fromRight; x: -root.bend }
    Bend { visible: root.fromTop || root.fromLeft; x: root.width; turned: true }
    // Under the panel, at the side of the frame it lies on
    Bend { visible: root.fromRight; x: root.width - root.lap - root.bend; y: root.height - 1; z: 2 }
    Bend { visible: root.fromLeft; x: root.lap; y: root.height; turned: true }

    // Made the first time it is cut in: most plates never are
    Loader {
        id: cutter
        anchors.fill: parent
        active: false
        // A panel is cut in as its window comes: it waits until the window is there
        sourceComponent: Engrave { hold: Theme.durFast }
    }

    Stage {
        id: inner
        anchors.fill: parent
        strixStage: root.stage
    }
}
