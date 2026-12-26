// A small dot: unread, in the accent. live: something is recorded right now, it breathes and is red in every album.
import QtQuick

Rectangle {
    property bool live: false
    property real breath: 1

    implicitWidth: Theme.space1
    implicitHeight: Theme.space1
    radius: width / 2
    color: live ? Theme.alert : Theme.accent
    opacity: live && !Theme.reducedMotion ? breath : 1

    SequentialAnimation on breath {
        running: parent && live && !Theme.reducedMotion
        loops: Animation.Infinite
        NumberAnimation { from: 1; to: 0.35; duration: Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
        NumberAnimation { from: 0.35; to: 1; duration: Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
    }
}
