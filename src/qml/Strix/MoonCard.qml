// After an effect From Uiverse.io by JohnnyCSilva - https://uiverse.io/JohnnyCSilva/quick-chicken-16
// MIT License, Copyright (c) JohnnyCSilva (João Silva)
// The moon of tonight on a card. Under the pointer or with the keyboard it comes near, loses its edge and floats
// behind what there is to say about it.
//   MoonCard { full: Theme.sky ? Theme.sky.moon.lit : 1; title: "Moon"; text: "93 % lit\nHigh at 01:40" }
import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    /// How much of it is lit, 0 to 1, and from where: 0 from the right, as it grows in the north
    property real full: 1
    property real lean: 0
    property string title
    // text: one or two short lines
    /// It is near
    property bool open: hovered || visualFocus

    /// 0 far away, 1 near
    property real near: open ? 1 : 0
    Behavior on near { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

    implicitWidth: 200
    implicitHeight: 262
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    Accessible.name: title + " " + text

    scale: Theme.reducedMotion ? 1 : 1 + 0.04 * near - (down ? 0.03 : 0)
    rotation: Theme.reducedMotion ? 0 : -near
    Behavior on scale { enabled: control.down; NumberAnimation { duration: Theme.durInstant } }

    background: Rectangle {
        radius: Theme.radiusLg
        color: Theme.surfaceRaised
        antialiasing: true
        Lit { radius: parent.radius; lies: 2.2; dust: 0; answers: false }
        FocusRing { target: control; targetRadius: Theme.radiusLg }
    }
    contentItem: Item {
        Phase {
            id: moon
            property real lift: 0
            anchors.centerIn: parent
            anchors.verticalCenterOffset: lift
            width: Math.min(control.width, control.height) * (0.37 + 0.51 * control.near)
            height: width
            full: control.full
            lean: control.lean
            blur: 0.09 * control.near
            glow: 0.4 + 0.3 * control.near
            // Darker, so one can read on it
            ink: Theme.mix(Theme.light, Theme.surface, 0.56 * control.near)
            ring: Theme.alpha(Theme.light, 0.6 * (1 - 0.7 * control.near))
        }
        SequentialAnimation {
            running: control.open && !Theme.reducedMotion
            loops: Animation.Infinite
            onStopped: down1.restart()
            NumberAnimation { target: moon; property: "lift"; to: -18; duration: 1.1 * Theme.durLoop; easing.type: Easing.InOutSine }
            NumberAnimation { target: moon; property: "lift"; to: 0; duration: 1.1 * Theme.durLoop; easing.type: Easing.InOutSine }
        }
        NumberAnimation { id: down1; target: moon; property: "lift"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        Column {
            anchors.centerIn: parent
            width: parent.width - 2 * Theme.space3
            opacity: Math.max(0, 2 * control.near - 1)
            Label { width: parent.width; text: control.title; textStyle: "title"; horizontalAlignment: Text.AlignHCenter }
            Label { width: parent.width; text: control.text; textStyle: "label"; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap }
        }
    }
}
