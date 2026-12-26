// The light of the sky on a plate (Theme.sky). The sun and the moon of the picture shine on everything
// that lies on it: the edge that looks at them is lit, a little of the light lies on the plate there, and
// a fine field of dots shows in it. The same dots come up around the pointer where the plate is a stage.
// It fills its parent, the plate, and draws again only when the light, the plate or the pointer moves;
// where Qt draws in software it shows nothing.
//   Rectangle { radius: Theme.radiusMd; Lit { radius: parent.radius } }
//   Lit { radius: parent.radius; lies: 2.4; dust: 1.4; answers: false }      // a chosen row
import QtQuick
import QtQuick.Window

ShaderEffect {
    id: root

    property real radius: Theme.radiusMd
    /// The four corners by themselves: top left, top right, bottom right, bottom left
    property vector4d corners: Qt.vector4d(radius, radius, radius, radius)
    /// 0 for a side that joins another plate: left, top, right, bottom
    property vector4d open: Qt.vector4d(1, 1, 1, 1)
    /// How strong the edge, the light on the plate and the dots are
    property real edge: 1
    property real lies: 1
    property real dust: 1
    /// The dots answer the pointer
    property bool answers: true
    /// Off: the light is not that of the sky; whoever draws the plate says where it stands (`from`)
    property bool aimed: true
    /// -1: the plate lies around the outside, its edge looks inwards
    property real turn: 1

    anchors.fill: parent
    visible: GraphicsInfo.api !== GraphicsInfo.Software && width > 0 && height > 0

    property size size: Qt.size(width, height)
    property point from: Qt.point(0, 0)
    property color ink: Theme.light
    property real rim: edge * Theme.lightPower
    property real pool: lies * Theme.lightPower
    property real dots: dust * Theme.lightPower
    readonly property Item stage: answers ? Theme.stageOf(root) : null
    property point pointer: stage && near > 0 ? root.mapFromItem(stage, stage.pointer.x, stage.pointer.y) : Qt.point(-9999, -9999)
    property real near: stage && stage.pointer.over ? 1 : 0
    Behavior on near { NumberAnimation { duration: Theme.durSlow } }
    fragmentShader: Qt.resolvedUrl("lit.frag.qsb")

    /// Where the light stands, seen from here. A window does not know its place: a large one is taken to stand in the
    /// middle of the screen, a small one at its upper left
    function aim() {
        const w = root.Window.window
        if (!w || !root.visible || !root.aimed) return
        const sw = Screen.width, sh = Screen.height, o = root.mapToItem(null, 0, 0)
        const dx = w.width > 0.5 * sw ? (sw - w.width) / 2 : 0, dy = w.height > 0.5 * sh ? (sh - w.height) / 2 : 0
        root.from = Qt.point(Theme.lightAt.x * sw - dx - o.x, Theme.lightAt.y * sh - dy - o.y)
    }
    Component.onCompleted: Qt.callLater(root.aim)
    onVisibleChanged: Qt.callLater(root.aim)
    onWidthChanged: Qt.callLater(root.aim)
    onHeightChanged: Qt.callLater(root.aim)
    Connections { target: Theme; function onLightAtChanged() { root.aim() } }
    Connections { target: root.parent; function onXChanged() { Qt.callLater(root.aim) } function onYChanged() { Qt.callLater(root.aim) } }
}
