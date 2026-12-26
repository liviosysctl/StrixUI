// After an effect From Uiverse.io by Praashoo7 - https://uiverse.io/Praashoo7/angry-starfish-78
// MIT License, Copyright (c) Praashoo7 (Prashant)
// The drawing of a Switch { look: "bar" }: a groove, and a stroke that turns around once on its way across and is
// light when it arrives.
import QtQuick

Item {
    id: root

    required property var control
    /// How far the stroke is on its way
    property real way: control.checked ? 1 : 0
    Behavior on way { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

    Raised {
        anchors.fill: parent
        air: 0
        rise: -1
        radius: Theme.radiusMd
        readonly property color ground: Theme.mix(LightFall.clayFar, LightFall.clayNear, root.control.hovered ? 1 : 0.6)
        near: Theme.mix(ground, Theme.accentText, 0.26 * root.way)
        far: Theme.mix(ground, Theme.accentText, 0.18 * root.way)
    }
    Ray {
        x: Theme.space2 + (parent.width - 2 * Theme.space2 - width) * root.way
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: 22
        rotation: 360 * root.way
        ink: Theme.mix(Theme.alpha(Theme.text, 0.55), Theme.accentText, root.way)
        glow: 0.62 * root.way
        scale: root.control.down ? 0.8 : 1
        Behavior on scale { NumberAnimation { duration: Theme.durFast } }
    }
}
