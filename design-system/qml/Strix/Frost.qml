// Frosted glass where the compositor blurs nothing behind a plate: a plate in the window of the
// wallpaper (the widgets of the desktop) or on the lock screen. It shows the part of the picture
// under the plate, blurred, cut to its corners, and stands under the plate at its size:
//   Item { Frost { anchors.fill: parent; source: wall.source; area: wall; at: Qt.point(x, y) }
//          Surface { anchors.fill: parent } }
// `at` is where it stands in `area`. Its default is read once; where the plate moves, the owner
// binds it to what moves (a binding to mapToItem does not follow a move of a parent).
// The picture is decoded small, as it is only seen blurred, and is shared by every Frost on it.
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property url source
    property Item area: null
    property point at: area ? mapToItem(area, 0, 0) : Qt.point(0, 0)
    property real radius: Theme.radiusLg

    visible: source.toString() !== "" && area !== null

    Item {
        id: under
        anchors.fill: parent
        visible: false
        clip: true
        layer.enabled: root.visible
        Image {
            x: -root.at.x
            y: -root.at.y
            width: root.area ? root.area.width : 0
            height: root.area ? root.area.height : 0
            source: root.source
            sourceSize: Qt.size(640, 0)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
        }
    }
    Rectangle {
        id: shape
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: root.visible
    }
    MultiEffect {
        anchors.fill: parent
        source: under
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: 32
        maskEnabled: true
        maskSource: shape
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}
