// The one plate of the system: smoked glass with a fine grain, a hair line, the corners of every
// plate and a shadow. Widgets, panels, dialogs, menus and the plates of the top bar stand on it.
// A plate that holds its content with padding rounds by radius-lg. One that holds controls near its
// edge names that distance as `inset`: its corners then round by radius-md plus the inset and run
// parallel to the corners of the controls inside. The small floating plates (pop) round like a control.
// A panel is a stage of its own (`stage`): what stands on it answers the pointer and a press that
// runs across it. engrave(x, y) cuts it in from there as it opens (motion.md).
//   Surface { elevation: "pop"; ... }
//   Surface { inset: Theme.space2; ListRow { x: Theme.space2; y: Theme.space2 } }
//   Surface { stage: true; Connections { target: presence; function onOpenChanged() { panel.engrave(0, 0) } } }
import QtQuick
import QtQuick.Effects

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
    /// The grain on the glass, 0 for none
    property real grain: Theme.grain
    /// The colour of the smoke: a control on glass of its own raises it under the pointer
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
    readonly property var sh: shadows[elevation]

    Rectangle {
        id: ground
        anchors.fill: parent
        radius: root.radius
        topLeftRadius: root.squareTopLeft ? 0 : root.radius
        topRightRadius: root.squareTopRight ? 0 : root.radius
        bottomLeftRadius: root.squareBottomLeft ? 0 : root.radius
        bottomRightRadius: root.squareBottomRight ? 0 : root.radius
        border.width: Theme.lineHair
        border.color: root.borderColor
        // A little light on the upper edge, as on glass that stands upright
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.smoke(Theme.mix(root.tint, Theme.text, 0.07)) }
            GradientStop { position: 1; color: Theme.smoke(root.tint) }
        }
        layer.enabled: !!root.sh
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, root.sh ? root.sh[2] : 0)
            shadowVerticalOffset: root.sh ? root.sh[0] : 0
            blurMax: 64
            shadowBlur: root.sh ? root.sh[1] / 64 : 0
        }
    }

    // The grain: one pass on the graphics card, nothing where Qt draws in software
    ShaderEffect {
        anchors.fill: parent
        visible: root.grain > 0 && GraphicsInfo.api !== GraphicsInfo.Software
        property real strength: root.grain
        property real radius: root.radius
        property size size: Qt.size(width, height)
        fragmentShader: Qt.resolvedUrl("grain.frag.qsb")
    }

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
