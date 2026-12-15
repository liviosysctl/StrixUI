// The tall slanted card of the theme picker: the plate of an album cut as a parallelogram with
// rounded corners. selected: it comes to full light and shows the name in serif italic with a
// caption, and the lens where it would stand on the desktop.
// lift, from 0 to 1, is how far it has widened into the chosen card. It follows `selected` at once;
// a carousel binds it to its own position, so all its cards move as one however fast it is turned.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property url source
    property string name
    property string caption
    property color accent: Theme.accent
    property bool selected: false
    property real lift: selected ? 1 : 0
    /// Where the lens stands on the plate, as shares of its width and height; below 0 for no lens
    property point lens: Qt.point(-1, -1)
    readonly property int skew: 44
    readonly property int narrow: 110
    readonly property int wide: 528
    readonly property real corner: Theme.radiusLg
    // How far a corner reaches along the slanted edge, as x and y
    readonly property real slant: Math.sqrt(skew * skew + height * height)
    readonly property real cx: corner * skew / slant
    readonly property real cy: corner * height / slant

    signal clicked()

    width: narrow + (wide - narrow) * lift
    height: 292 + 38 * lift

    // The plate cropped to the card around its middle. The shape fills
    // with this layer: an Image alone would hand over its whole picture unscaled, and a narrow
    // card would show only its dark corner.
    Item {
        id: art
        anchors.fill: parent
        visible: false
        layer.enabled: true
        layer.smooth: true
        Image {
            anchors.fill: parent
            source: root.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            // Decoded at twice the height of the card, not at the size of a wallpaper: a
            // carousel of albums holds a few megabytes instead of one screen's worth for each
            sourceSize: Qt.size(0, 500)
            // The last picture stays until the next one is there (dark to light)
            retainWhileLoading: true
        }
    }

    // The outline: the parallelogram with every corner rounded by radius-lg
    component Outline: ShapePath {
        startX: root.skew + root.corner
        startY: 0
        PathLine { x: root.width - root.corner; y: 0 }
        PathQuad { controlX: root.width; controlY: 0; x: root.width - root.cx; y: root.cy }
        PathLine { x: root.width - root.skew + root.cx; y: root.height - root.cy }
        PathQuad { controlX: root.width - root.skew; controlY: root.height; x: root.width - root.skew - root.corner; y: root.height }
        PathLine { x: root.corner; y: root.height }
        PathQuad { controlX: 0; controlY: root.height; x: root.cx; y: root.height - root.cy }
        PathLine { x: root.skew - root.cx; y: root.cy }
        PathQuad { controlX: root.skew; controlY: 0; x: root.skew + root.corner; y: 0 }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Outline { fillItem: art; strokeColor: "transparent" }
        // the veil of cards that are not chosen: darker, but the plate stays to be seen; the
        // chosen card keeps a little of it at its foot, under the name
        Outline {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: 0; y2: root.height
                GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, (hover.hovered ? 0.2 : 0.45) * (1 - root.lift)) }
                GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.45 + 0.35 * root.lift) }
            }
        }
        // the cream edge: a hair of light on every card, clear on the chosen one
        Outline { fillColor: "transparent"; strokeColor: Theme.alpha(Theme.line, 0.1 + 0.5 * root.lift); strokeWidth: Theme.lineHair }
    }

    // The lens, where it would stand on this plate: the picture covers the card by its height
    Rectangle {
        readonly property real pictureWidth: Math.max(root.width, root.height * 16 / 9)
        visible: root.lens.x >= 0 && opacity > 0
        opacity: Math.max(0, 2 * root.lift - 1)
        width: 0.36 * root.height
        height: width
        radius: width / 2
        x: root.width / 2 + (root.lens.x - 0.5) * pictureWidth - width / 2
        y: root.lens.y * root.height - height / 2
        color: Theme.alpha(Theme.text, 0.1)
        border.width: Theme.lineHair
        border.color: Theme.alpha(Theme.text, 0.45)
    }

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: root.clicked() }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.space4
        // The name comes once the card is more than half open
        opacity: Math.max(0, 2 * root.lift - 1)
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: root.name; textStyle: "emblem" }
        Row {
            // Only for a card that says something about its picture
            visible: root.caption !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.space2
            Rectangle { width: Theme.space1; height: Theme.space1; radius: width / 2; color: root.accent; anchors.verticalCenter: parent.verticalCenter }
            // Inside the slanted edges: a long caption ends in an ellipsis instead of running out of the card
            Label { text: root.caption; textStyle: "caption"; color: Theme.textMuted
                width: Math.min(implicitWidth, root.width - 2 * root.skew - 2 * Theme.space4); elide: Text.ElideRight }
        }
    }
}
