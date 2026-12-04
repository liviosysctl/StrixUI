// The one plate of the system: smoked glass with a hair line, the corners of every plate and a
// shadow. Panels, cards that float, dialogs, menus and the buttons of the top bar stand on it.
// A plate that holds controls near its edge names that distance as `inset`: its corners then round
// by radius-md plus the inset and run parallel to the corners of the controls inside.
// A panel is a stage of its own (`stage`): what stands on it leans toward the pointer and answers
// a press that runs across it. engrave(x, y) cuts it in from there as it opens (motion.md).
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
    property real radius: Theme.radiusMd + inset
    /// The colour of the smoke: a control on glass of its own raises it under the pointer
    property color tint: Theme.surface
    property color borderColor: Theme.glassEdge
    default property alias content: inner.data
    /// What stands on it follows the pointer and answers presses (Stage)
    property bool stage: false
    /// The stage it holds, for a wave from outside: panel.waves.waveFrom(button, "pulse")
    readonly property alias waves: inner
    /// The engraving runs: it is cut in
    readonly property bool cutting: !!cutter.item && cutter.item.running

    /// Cut in from x, y like an engraving, as a panel opens; from its middle without them
    function engrave(x, y) {
        if (Theme.reducedMotion) return
        cutter.active = true
        cutter.item.play(x, y)
    }
    /// The same from a share of its size: engraveFrom(0.5, 0) cuts in from the middle of the top
    function engraveFrom(fx, fy) {
        if (Theme.reducedMotion) return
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
