// After an effect From Uiverse.io by JohnnyCSilva - https://uiverse.io/JohnnyCSilva/ugly-stingray-77
// MIT License, Copyright (c) JohnnyCSilva (João Silva)
// A message about the day with a small sky beside it: under the pointer or with the keyboard it comes a little
// nearer, and in its picture the sun wanes to a moon and it becomes night.
//   NoteCard { title: "Sunset"; time: "16:41"; text: "The night light is on now."; onClicked: page.open("night") }
// Messages of apps: Notification. The state of a view: Notice.
import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    property string title
    property string time
    // text: what there is to say, one or two lines
    /// How much of the night is in the picture, 0 to 1
    property real night: hovered || visualFocus ? 1 : 0
    Behavior on night { NumberAnimation { duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

    implicitWidth: 330
    implicitHeight: 78
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    Accessible.name: title + ", " + time + ". " + text

    // Nearer by no more than a few pixels on every side, however wide it is
    scale: Theme.reducedMotion ? 1 : 1 + night * Math.min(0.05, 18 / Math.max(1, width)) - (down ? 0.02 : 0)
    Behavior on scale { enabled: control.down; NumberAnimation { duration: Theme.durInstant } }

    background: Rectangle {
        radius: Theme.radiusLg
        color: Theme.mix(Theme.surfaceRaised, Theme.text, 0.045)
        RectangularShadow { z: -1; anchors.fill: parent; offset.y: 12; blur: 36; radius: Theme.radiusLg; color: Qt.rgba(0, 0, 0, 0.3 + 0.15 * control.night) }
        Lit { radius: parent.radius; dust: 0; lies: 1 + control.night; answers: false }
        FocusRing { target: control; targetRadius: Theme.radiusLg }
    }
    contentItem: Item {
        Rectangle {
            id: sky
            x: Theme.space3
            anchors.verticalCenter: parent.verticalCenter
            width: 54
            height: 54
            radius: Theme.radiusMd
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.mix(Theme.lightDay, Theme.mix(Theme.surface, Theme.lightStars, 0.09), control.night) }
                GradientStop { position: 1; color: Theme.mix(Theme.lightLow, Theme.mix(Theme.surface, Theme.lightDusk, 0.32), control.night) }
            }
            // The sun, and what is left of it
            Phase {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -2 - 3 * control.night
                width: 20
                full: 1 - 0.7 * control.night
                lean: Math.PI - 0.5
                glow: 1.6 - 1.3 * control.night
                seas: control.night
                ink: Theme.mix(Theme.mix(Theme.lightDay, Qt.rgba(1, 1, 1, 1), 0.75), Theme.lightMoon, control.night)
                ring: "transparent"
            }
        }
        Column {
            anchors { left: sky.right; leftMargin: Theme.space3; right: parent.right; rightMargin: Theme.space4; verticalCenter: parent.verticalCenter }
            Item {
                width: parent.width
                height: head.height
                Label { id: head; width: parent.width - when.implicitWidth - Theme.space2; text: control.title; textStyle: "heading"; elide: Text.ElideRight }
                Label { id: when; anchors { right: parent.right; baseline: head.baseline } text: control.time; textStyle: "caption"; color: Theme.textMuted }
            }
            Label { width: parent.width; text: control.text; textStyle: "caption"; color: Theme.textMuted; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight }
        }
    }
}
