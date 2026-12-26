// Where the light falls from, for what stands out of a plate or is sunk into it: its shadow lies on the other side
// (WaitRaised, Well, SceneButton, Cubes). The same everywhere on the screen, as the sun is far away. A light on an
// edge is Lit, which knows its own place.
pragma Singleton
import QtQuick

QtObject {
    /// The way to the sun or the moon of the picture, one long. It never stands lower than what it shines on
    readonly property real x: Math.max(-0.94, Math.min(0.94, (Theme.lightAt.x - 0.5) * 2.4))
    readonly property real y: -Math.sqrt(1 - x * x)

    /// A plate or a moon that is lit because it is chosen, on, or the one main action: the light, further into the
    /// colour of the picture. `inkOnLight` is written on it. A thin mark (a stroke, a caret, a symbol) takes accentText
    readonly property color glow: Theme.mix(Theme.light, Theme.accentText, Theme.lightGlow)

    /// The second colour of what glows: that of the picture as it burns, and at dusk, when the light itself is red, deeper
    readonly property color ember: Theme.mix(Theme.accentText, Theme.accent, Theme.night ? 0.35 : 0.35 + 0.4 * Math.max(0, Math.min(1, (3 - Theme.sunAlt) / 5)))
    /// What it burns down to
    readonly property color ash: Theme.mix(Theme.surface, ember, 0.24)

    /// What is raised is a little brighter where it looks at the light
    readonly property color clayNear: Theme.mix(Theme.surfaceRaised, Theme.text, 0.02)
    readonly property color clayFar: Theme.mix(Theme.surface, Theme.surfaceRaised, 0.45)
}
