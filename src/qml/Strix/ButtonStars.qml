// After an effect From Uiverse.io by JkHuger - https://uiverse.io/JkHuger/fat-bat-0
// MIT License, Copyright (c) JHEY - https://codepen.io/jh3y/pen/LYJMPBL, Jhey - https://codepen.io/jh3y/pen/LYJMPBL
// Button { effect: "stars" }: a glint goes around it. Under the pointer the night comes up around the button, light
// rises in it, and its three stars hop one after the other. They stand in place of iconName. For one button that ends
// the day, not for a row of them.
import QtQuick
import QtQuick.Shapes

ButtonFace {
    id: face
    tall: Theme.control + Theme.space4
    before: Theme.space4 + sign.width + Theme.space2
    after: Theme.space5
    radius: height / 2

    property real up: awake ? 1 : 0
    Behavior on up { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    property real push: down ? 1 : 0
    Behavior on push { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    onAwakeChanged: if (awake && !Theme.reducedMotion) hop()
    signal hop()

    ShaderEffect {
        anchors.centerIn: parent
        width: 1.8 * face.width
        height: 3.8 * face.height
        opacity: face.up
        visible: opacity > 0
        property size size: Qt.size(width, height)
        property real time: 0
        property color ink: Theme.light
        fragmentShader: Qt.resolvedUrl("night.frag.qsb")
        // An hour of it. It holds while the button sleeps and goes on from there
        NumberAnimation on time { from: 0; to: 3600; duration: 3600000; loops: Animation.Infinite; running: !Theme.reducedMotion; paused: running && face.up === 0 }
    }
    Item {
        anchors.fill: parent
        // It comes nearer, and pressed it goes back
        scale: Theme.reducedMotion ? 1 : 1 + 0.08 * face.up * (1 - face.push)

        // It goes round only while the button is meant
        Loop { id: round; running: face.awake; duration: 2 * Theme.durLoop }
        ShaderEffect {
            anchors.fill: parent
            anchors.margins: -air
            property size size: Qt.size(face.width, face.height)
            property real air: Theme.space8
            property real up: face.up
            property real way: round.way
            property color ink: Theme.light
            property color ground: Theme.mix(LightFall.clayFar, LightFall.clayNear, 0.4)
            property color hair: Theme.rowLine
            fragmentShader: Qt.resolvedUrl("stars.frag.qsb")
        }
        Item {
            id: sign
            x: Theme.space4
            anchors.verticalCenter: parent.verticalCenter
            width: 26
            height: 26
            Repeater {
                model: [
                    { path: "M15 5c.9 4.2 2.8 6.1 7 7-4.2.9-6.1 2.8-7 7-.9-4.2-2.8-6.1-7-7 4.2-.9 6.100-2.8 7-7Z", x: 15, y: 12, to: 0.5, wait: 0.22 },
                    { path: "M6 14c.5 2.4 1.6 3.5 4 4-2.4.5-3.5 1.6-4 4-.5-2.4-1.6-3.5-4-4 2.4-.5 3.5-1.6 4-4Z", x: 6, y: 18, to: 1.5, wait: 0.32 },
                    { path: "M6.500 3.500c.25 1.2.8 1.75 2 2-1.200.25-1.75.8-2 2-.25-1.200-.8-1.75-2-2 1.200-.25 1.75-.8 2-2Z", x: 6.5, y: 5.5, to: 2.2, wait: 0.47 }
                ]
                Shape {
                    id: star
                    required property var modelData
                    width: 24
                    height: 24
                    preferredRendererType: Shape.CurveRenderer
                    transform: [
                        Scale { id: size; origin.x: star.modelData.x; origin.y: star.modelData.y; yScale: xScale },
                        Scale { xScale: sign.width / 24; yScale: xScale }
                    ]
                    ShapePath { strokeColor: "transparent"; fillColor: words.color; PathSvg { path: star.modelData.path } }
                    SequentialAnimation {
                        id: hops
                        PauseAnimation { duration: 1000 * star.modelData.wait }
                        NumberAnimation { target: size; property: "xScale"; to: star.modelData.to; duration: Theme.durBase; easing.type: Easing.InOutQuad }
                        PauseAnimation { duration: 1.3 * Theme.durFast }
                        NumberAnimation { target: size; property: "xScale"; to: 1; duration: Theme.durBase; easing.type: Easing.InOutQuad }
                    }
                    Connections { target: face; function onHop() { hops.restart() } }
                }
            }
        }
        Label {
            id: words
            anchors.verticalCenter: parent.verticalCenter
            x: face.before
            width: face.width - face.before - face.after
            text: face.control.text
            textStyle: "label"
            color: Theme.mix(Theme.textMuted, Theme.text, face.up)
            elide: Text.ElideRight
        }
    }
}
