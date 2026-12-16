// The picture of what plays, cut to the corners it is given, with the hair line every picture gets
// (white at a tenth, so it never picks up the plate under it). Without a picture, or while it loads,
// a quiet well with a note stands in its place.
//   Cover { width: 136; height: 136; source: player.trackArtUrl; radius: Theme.radiusMd }
import QtQuick
import QtQuick.Effects

Item {
    id: root

    property url source
    property real radius: Theme.radiusMd
    readonly property bool shown: image.status === Image.Ready

    implicitWidth: 136
    implicitHeight: 136

    Rectangle {
        anchors.fill: parent
        visible: !root.shown
        radius: root.radius
        color: Theme.alpha(Theme.surfaceSunken, 0.55)
        Icon {
            anchors.centerIn: parent
            name: "music"
            size: Math.max(Theme.icon, Math.round(Math.min(root.width, root.height) * 0.22))
            color: Theme.textMuted
        }
    }
    Image {
        id: image
        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(Math.ceil(root.width * 2), Math.ceil(root.height * 2))
        visible: false
    }
    Rectangle {
        id: mask
        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: root.shown
    }
    MultiEffect {
        anchors.fill: parent
        visible: root.shown
        source: image
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: Theme.lineHair
        border.color: Qt.rgba(1, 1, 1, 0.1)
    }
}
