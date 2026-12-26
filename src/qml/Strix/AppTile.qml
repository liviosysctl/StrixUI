// After an effect From Uiverse.io by 0xnihilism - https://uiverse.io/0xnihilism/pretty-fireant-33
// MIT License, Copyright (c) 0xnihilism (0xNihilist )
// The way into a part of an app: a tile with one large symbol. Under the pointer it lifts off towards the light, the
// light runs over it, and the symbol turns and makes room for the name.
//   AppTile { iconName: "sun"; text: "Today"; note: "Saturday"; onClicked: pages.open("today") }
//   AppTile { picture: iconOf(app); text: app.name; named: true }       // an app with a picture of its own
import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    property string iconName
    /// A picture in the place of the symbol. It has a top and a bottom, so it does not turn
    property url picture
    /// A second line under the name
    property string note
    /// How bright its edge is while it lies, 0 to 1: less where many of them stand side by side
    property real edge: 1
    /// Always show the name, not only under the pointer
    property bool named: false

    /// 0 lies, 1 lifted
    readonly property bool awake: enabled && (hovered || visualFocus)
    property real up: awake ? 1 : 0
    Behavior on up { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    /// Too small for the large letters: its name is a small line under the symbol
    readonly property bool little: width < 3 * Theme.control
    /// 0 only the symbol, 1 the symbol over the name
    readonly property real told: named ? 1 : up
    /// It goes to the side the light comes from
    readonly property int side: LightFall.x < 0 ? -1 : 1
    readonly property real slant: side * (0.55 + 0.45 * Math.abs(LightFall.x))

    implicitWidth: 4 * Theme.control
    implicitHeight: implicitWidth
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    Accessible.role: Accessible.Button
    Accessible.name: note ? text + ", " + note : text

    contentItem: Item {
        // What is drawn moves inside: the place that is pressed stays, or the edge would tremble under the pointer
        Item {
            id: tile
            readonly property real lift: Theme.reducedMotion ? 0 : control.up * (1 - 0.5 * push)
            /// Pressed it goes halfway back
            property real push: control.down ? 1 : 0
            Behavior on push { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            width: parent.width
            height: parent.height
            x: 6 * control.slant * lift
            y: -6 * lift
            rotation: -control.side * lift

            Loop { id: bands; running: control.awake }
            ShaderEffect {
                anchors.fill: parent
                anchors.margins: -air
                property size size: Qt.size(tile.width, tile.height)
                property real air: Theme.space7
                property real radius: Theme.radiusLg
                property real up: control.up
                property real edge: control.edge
                property real way: bands.way
                property vector2d fall: Qt.vector2d(LightFall.x, LightFall.y)
                property vector2d drop: Qt.vector2d(-control.slant, 1).times(4 + 6 * tile.lift)
                property color ink: Theme.light
                property color ground: Theme.mix(LightFall.clayFar, LightFall.clayNear, 0.4)
                property color near: Theme.mix(ground, Theme.light, 0.24)
                fragmentShader: Qt.resolvedUrl("tile.frag.qsb")
            }
            Image {
                visible: control.picture.toString() !== ""
                anchors.fill: sign
                scale: sign.scale
                source: control.picture
                sourceSize: Qt.size(2 * width, 2 * height)
                asynchronous: true
            }
            Icon {
                id: sign
                visible: control.picture.toString() === ""
                anchors.horizontalCenter: parent.horizontalCenter
                y: (parent.height - height) / 2 - (words.height + Theme.space2) / 2 * control.told
                size: 62
                stroke: 2.4
                name: control.iconName
                tinted: false
                color: Theme.light
                scale: (1 - 0.32 * control.told) * swell * (control.down ? 0.92 : 1)
                property real swell: 1

                // Around once in two pushes. When the pointer goes it takes the short way back
                SequentialAnimation {
                    running: control.awake && sign.visible && !Theme.reducedMotion
                    loops: Animation.Infinite
                    onStopped: rest.start()
                    ParallelAnimation {
                        NumberAnimation { target: sign; property: "rotation"; from: 0; to: 180; duration: 1.4 * Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                        NumberAnimation { target: sign; property: "swell"; to: 1.1; duration: 1.4 * Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                    }
                    ParallelAnimation {
                        NumberAnimation { target: sign; property: "rotation"; to: 360; duration: 1.4 * Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                        NumberAnimation { target: sign; property: "swell"; to: 1; duration: 1.4 * Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                    }
                }
                ParallelAnimation {
                    id: rest
                    RotationAnimation { target: sign; to: 0; direction: RotationAnimation.Shortest; duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                    NumberAnimation { target: sign; property: "swell"; to: 1; duration: Theme.durSlow }
                }
            }
            Column {
                id: words
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height / 2 + 0.34 * sign.size - Theme.space3 + Theme.space1 * (1 - control.told)
                width: parent.width - 2 * (control.little ? Theme.space1 : Theme.space3)
                opacity: control.told
                Label { width: parent.width; text: control.text; textStyle: control.little ? "micro" : "heading"; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
                Label { visible: text !== ""; width: parent.width; text: control.note; textStyle: "caption"; color: Theme.mix(Theme.textMuted, Theme.text, 0.6); horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
            }
        }
        FocusRing { target: control; targetRadius: Theme.radiusLg }
    }
}
