// After an effect From Uiverse.io by Cybercom682 - https://uiverse.io/Cybercom682/empty-wolverine-58
// MIT License, Copyright (c) Cybercom682
// The ground of a Notice with `sweep`: the light of its kind lies at its beginning, and under the pointer it runs
// over the whole row. Only Notice uses it.
import QtQuick

Rectangle {
    id: root

    /// Its light: that of the sky, or red where something is wrong
    property color ink: Theme.light
    /// How far the light has run, 0 to 1
    property real over: here.hovered ? 1 : 0
    Behavior on over { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    /// What the row grows by, a few pixels at each end
    readonly property real grow: Theme.reducedMotion ? 1 : 1 + over * Math.min(0.05, 20 / Math.max(1, width))

    HoverHandler { id: here }
    radius: Theme.radiusMd
    color: Theme.fieldGround
    border.width: Theme.lineHair
    border.color: Theme.mix(Theme.rowLine, Theme.alpha(ink, 0.42), over)
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.alpha(root.ink, 0.26) }
            GradientStop { position: 0.46 + 0.54 * root.over; color: Theme.alpha(root.ink, 0.04 * root.over) }
        }
    }
}
