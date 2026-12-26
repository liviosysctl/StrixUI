// Where the light falls from, for what stands out of a plate or is sunk into it: its shadow lies on the other side
// (WaitRaised, Well, SceneButton, Cubes). The same everywhere on the screen, as the sun is far away. A light on an
// edge is Lit, which knows its own place.
pragma Singleton
import QtQuick

QtObject {
    /// The way to the sun or the moon of the picture, one long. It never stands lower than what it shines on
    readonly property real x: Math.max(-0.94, Math.min(0.94, (Theme.lightAt.x - 0.5) * 2.4))
    readonly property real y: -Math.sqrt(1 - x * x)

    /// The second colour of what glows: the red of the evening, and at dusk, when the light itself has it, a deeper one
    readonly property color ember: {
        const c = Theme.lightDusk, dusk = Theme.night ? 0 : Math.max(0, Math.min(1, (3 - Theme.sunAlt) / 5))
        return Qt.hsva((c.hsvHue - 0.014 * dusk + 1) % 1, Math.min(1, c.hsvSaturation * (1 + 0.19 * dusk)), c.hsvValue * (1 - 0.25 * dusk), 1)
    }
    /// What it burns down to
    readonly property color ash: Theme.mix(Theme.surface, ember, 0.24)

    /// What is raised is a little brighter where it looks at the light
    readonly property color clayNear: Theme.mix(Theme.surfaceRaised, Theme.text, 0.02)
    readonly property color clayFar: Theme.mix(Theme.surface, Theme.surfaceRaised, 0.45)
}
