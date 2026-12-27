// A plate of an album as a small picture with rounded corners, for the tray of the theme picker.
// chosen: the one that is looked at, with a ring. current: the one on the desktop, with a dot under
// it. Both are in the accent of the picture.
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T

T.AbstractButton {
    id: root

    property url source
    property color accent: Theme.accent
    property bool chosen: false
    property bool current: false

    implicitWidth: 56
    implicitHeight: 40
    hoverEnabled: true
    focusPolicy: Qt.NoFocus
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Item {
        Item {
            id: art
            anchors.fill: parent
            visible: false
            layer.enabled: true
            layer.smooth: true
            Image { id: picture; anchors.fill: parent; source: root.source; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(0, 120) }
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            // It comes once the picture is there
            opacity: picture.status !== Image.Ready ? 0 : root.chosen ? 1 : root.hovered ? 0.95 : 0.8
            Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
            ShapePath {
                fillItem: art
                strokeColor: Qt.rgba(1, 1, 1, 0.1)
                strokeWidth: Theme.lineHair
                PathRectangle { width: root.width; height: root.height; radius: Theme.radiusMd }
            }
        }
        // The ring of the chosen plate, after a gap, as a focus ring stands
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: Theme.radiusMd + 3
            color: "transparent"
            border.width: 1.5
            border.color: root.accent
            opacity: root.chosen ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
        }
        Rectangle {
            visible: root.current
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.bottom
            anchors.topMargin: Theme.space1 + 1
            width: Theme.space1
            height: width
            radius: width / 2
            color: root.accent
        }
    }
}
