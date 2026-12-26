// After an effect From Uiverse.io by satyamchaudharydev - https://uiverse.io/satyamchaudharydev/plastic-bobcat-37
// MIT License, Copyright (c) satyamchaudharydev (satyam)
// The ground of a SearchField { soft: true }: a round groove at rest. With the keyboard in it its corners tighten and
// a line of light opens along its foot, from the middle to both sides.
import QtQuick

Item {
    id: root

    /// The field that is written in
    required property var field
    /// 0 at rest, 1 while it is written in
    property real awake: field.activeFocus ? 1 : 0
    Behavior on awake { NumberAnimation { duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    Raised {
        anchors.fill: parent
        air: 0
        rise: -1
        radius: root.height / 2 + (Theme.radiusSm - root.height / 2) * root.awake
        near: Theme.mix(LightFall.clayNear, Theme.text, hover.hovered ? 0.03 : 0)
        far: Theme.mix(LightFall.clayFar, LightFall.clayNear, 0.6)
    }
    HoverHandler { id: hover }
    // Qt gives it the keyboard when the button is let go; the line answers the press
    Connections { target: root.field; function onPressed() { root.field.forceActiveFocus(Qt.MouseFocusReason) } }
    Ray {
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        width: parent.width * root.awake
        height: Theme.lineBold
        visible: root.awake > 0
    }
}
