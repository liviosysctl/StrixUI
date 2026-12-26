// After an effect From Uiverse.io by Admin12121 - https://uiverse.io/Admin12121/plastic-goose-38
// MIT License, Copyright (c) Admin12121 (Admin12121)
// A large button that shows what it will do: a disk goes up, turns, and is put into its dock, then comes the check.
// It plays under the pointer and with the keyboard; for the one action of a page about backups or copies.
//   SceneButton { text: "Back up now"; onClicked: backup.start() }
// What can be pressed keeps its size while the picture draws together in its middle.
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    /// The symbol in the dock at the end
    property string iconName: "check"
    /// The scene is shown; it can also be set, while the backup really runs
    property bool playing: hovered || visualFocus

    implicitWidth: 340
    implicitHeight: 118
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    /// The parts of the scene: how high the disk and the dock are, how far the disk has turned, the check
    property real disk: 0
    property real turned: 0
    property real dock: 0
    property real tick: 0
    onPlayingChanged: if (playing) { back.stop(); play.restart() } else { play.stop(); back.restart() }

    ParallelAnimation {
        id: play
        SequentialAnimation {
            ParallelAnimation {
                NumberAnimation { target: control; property: "disk"; to: -74; duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
                NumberAnimation { target: control; property: "turned"; to: 90; duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
            }
            PauseAnimation { duration: Theme.durInstant }
            NumberAnimation { target: control; property: "disk"; to: -6; duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
        }
        SequentialAnimation {
            PauseAnimation { duration: Theme.durFlip }
            NumberAnimation { target: control; property: "dock"; to: 1; duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            PauseAnimation { duration: Theme.durFast }
            NumberAnimation { target: control; property: "tick"; to: 1; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring }
        }
    }
    ParallelAnimation {
        id: back
        NumberAnimation { target: control; property: "tick"; to: 0; duration: Theme.durFast }
        NumberAnimation { target: control; property: "dock"; to: 0; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeIn }
        NumberAnimation { target: control; property: "disk"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        NumberAnimation { target: control; property: "turned"; to: 0; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    }

    /// The picture over the whole button: 0 to 1
    property real wide: playing ? 1 : 0
    Behavior on wide { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

    /// The width of the picture at rest, and the room beside the text: less where the button is narrow
    readonly property real share: Math.min(1.04 * height, 0.36 * width)
    readonly property real gap: width < 300 ? Theme.space3 : Theme.space4

    contentItem: Item {
        Item {
            id: shell
            readonly property real small: Math.min(parent.width, 1.6 * parent.height)
            anchors.centerIn: parent
            width: parent.width + (small - parent.width) * control.wide
            height: parent.height
            scale: (1 + 0.03 * control.wide) * (control.down ? 0.97 : 1)
            Behavior on scale { enabled: control.down; NumberAnimation { duration: Theme.durInstant } }

            RectangularShadow { anchors.fill: parent; offset.y: 12; blur: 36; radius: Theme.radiusLg; color: Qt.rgba(0, 0, 0, 0.45) }
            Rectangle {
                anchors.fill: parent
                radius: Theme.radiusLg
                color: Theme.mix(Theme.surface, Theme.surfaceRaised, 0.8)
                Lit { radius: parent.radius; dust: 0; answers: false }
            }
            FocusRing { target: control; targetRadius: Theme.radiusLg }

            Rectangle {
                id: picture
                // Something of the light lies on it
                width: control.share * (1 - control.wide) + shell.width * control.wide
                height: parent.height
                color: Theme.mix(Theme.surfaceRaised, Theme.light, 0.05)
                topLeftRadius: Theme.radiusLg
                bottomLeftRadius: Theme.radiusLg
                topRightRadius: Theme.radiusLg * Math.max(0, 1 - (shell.width - width) / Theme.radiusLg)
                bottomRightRadius: topRightRadius
                Lit { corners: Qt.vector4d(picture.topLeftRadius, picture.topRightRadius, picture.bottomRightRadius, picture.bottomLeftRadius); open: Qt.vector4d(1, 1, control.wide, 1); lies: 3; dust: 0; answers: false }

                Item {
                    anchors.fill: parent
                    clip: true
                    Item {
                        id: disk
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: control.disk / 118 * parent.height
                        width: 74 / 118 * parent.height
                        height: 48 / 118 * parent.height
                        rotation: control.turned
                        readonly property real unit: height / 48
                        RectangularShadow { anchors.fill: parent; radius: 9; blur: 17; offset: Qt.vector2d(6, 8); color: Qt.rgba(0, 0, 0, 0.5) }
                        Shape {
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer
                            ShapePath {
                                strokeColor: "transparent"
                                fillGradient: LinearGradient {
                                    x1: disk.width * (0.5 - 0.5 * LightFall.x); y1: disk.height * (0.5 - 0.5 * LightFall.y)
                                    x2: disk.width * (0.5 + 0.5 * LightFall.x); y2: disk.height * (0.5 + 0.5 * LightFall.y)
                                    GradientStop { position: 0; color: Theme.mix(Theme.surfaceRaised, Theme.light, 0.5) }
                                    GradientStop { position: 1; color: Theme.light }
                                }
                                PathRectangle { width: disk.width; height: disk.height; radius: 9 }
                            }
                        }
                        Rectangle { x: 8 * disk.unit; y: 9 * disk.unit; width: parent.width - 2 * x; height: 13 * disk.unit; radius: 3; color: Theme.alpha(Theme.inkOnLight, 0.72) }
                        Repeater {
                            model: 3
                            Rectangle { required property int index; x: (8 + 10 * index) * disk.unit; y: 33 * disk.unit; width: 6 * disk.unit; height: width; radius: width / 2; color: Theme.alpha(Theme.inkOnLight, 0.72) }
                        }
                    }
                    // The dock comes up from below
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height - control.dock * 74 / 118 * parent.height
                        width: 82 * disk.unit
                        height: 78 * disk.unit
                        radius: 10
                        visible: control.dock > 0
                        gradient: Gradient {
                            GradientStop { position: 0; color: Theme.mix(Theme.surfaceRaised, Theme.text, 0.06) }
                            GradientStop { position: 1; color: Theme.surfaceRaised }
                        }
                        Lit { radius: parent.radius; edge: 1.4; dust: 0; answers: false }
                        // Its slot
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 9 * disk.unit
                            width: 54 * disk.unit
                            height: 7 * disk.unit
                            radius: 3
                            color: Theme.surfaceSunken
                            Rectangle { x: 2; width: parent.width - 4; height: 1; y: parent.height; color: Theme.alpha(Theme.text, 0.14) }
                        }
                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: (30 - 6 * (1 - control.tick)) * disk.unit
                            name: control.iconName
                            size: 26
                            stroke: 2
                            color: Theme.light
                            opacity: control.tick
                        }
                    }
                }
            }
            Item {
                x: picture.width
                width: parent.width - x
                height: parent.height
                clip: true
                opacity: 1 - control.wide
                visible: opacity > 0
                Label {
                    x: control.gap
                    width: control.width - control.share - 3 * control.gap - Theme.icon
                    anchors.verticalCenter: parent.verticalCenter
                    text: control.text
                    textStyle: "heading"
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                }
                Icon { x: control.width - control.share - control.gap - width; anchors.verticalCenter: parent.verticalCenter; name: "chevron-right"; color: Theme.text }
            }
        }
    }
}
