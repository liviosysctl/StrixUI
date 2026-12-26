// How far something is on a round scale of strokes: the strokes up to the value are lit, from the light into the colour
// of the picture, the last one glows, and in the middle stands the figure in words of its own.
//   Gauge { value: (heat - 20) / 70; figure: "59°"; label: "Load 17%" }
//   Gauge { value: NaN; figure: "–"; label: "Not measured" }        // there is no value
// It grows with its width, and its figure with it. For a timer that is turned to set: Dial.
import QtQuick
import QtQuick.Window

Item {
    id: root

    /// 0 to 1, NaN where there is none
    property real value: 0
    property string figure: isNaN(value) ? "–" : Math.round(value * 100) + "%"
    property string label
    /// How many strokes the scale has
    property int strokes: 54
    /// Off, it steps to a new value: for what is always in sight and measured again and again
    property bool glides: true

    readonly property bool told: !isNaN(value)
    /// On a stroke, never between two
    property real shown: told ? Math.round(Math.max(0, Math.min(1, value)) * strokes) / strokes : 0
    Behavior on shown { enabled: root.glides; NumberAnimation { duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    implicitWidth: 158
    implicitHeight: Math.round(width * 0.8)

    Accessible.role: Accessible.Indicator
    Accessible.name: figure + (label !== "" ? ", " + label : "")

    ShaderEffect {
        id: scale
        // The light of the last stroke may reach over the item
        readonly property real air: Theme.space3
        x: -air
        y: -air
        width: root.width + 2 * air
        height: root.height + 2 * air
        property size size: Qt.size(width, height)
        property real reach: root.width / 2 - Theme.space2
        property real middle: air + root.width / 2 - Theme.space1
        property real count: root.strokes
        property real at: root.told ? root.shown * root.strokes : -1
        property real fine: 1 / Screen.devicePixelRatio
        property color ink: Theme.light
        property color heart: Theme.accentText
        property color dim: Theme.alpha(Theme.text, 0.17)
        fragmentShader: Qt.resolvedUrl("gauge.frag.qsb")
    }
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.width / 2 - Theme.space1 - (big.height + small.height) / 2 + Theme.space1
        Label { id: big; anchors.horizontalCenter: parent.horizontalCenter; text: root.figure; textStyle: root.width >= 230 ? "emblem" : "title-lg"; lineHeight: root.width >= 230 ? 60 : 46; color: root.told ? Theme.text : Theme.textMuted }
        Label { id: small; anchors.horizontalCenter: parent.horizontalCenter; text: root.label; textStyle: "caption"; color: Theme.textMuted }
    }
}
