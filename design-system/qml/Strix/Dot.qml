// A small accent dot: unread, recording. live: it breathes.
import QtQuick

Rectangle {
    property bool live: false
    property real breath: 1

    implicitWidth: Theme.space1
    implicitHeight: Theme.space1
    radius: width / 2
    color: Theme.accent
    opacity: live && !Theme.reducedMotion ? breath : 1

    SequentialAnimation on breath {
        running: parent && live && !Theme.reducedMotion
        loops: Animation.Infinite
        NumberAnimation { from: 1; to: 0.35; duration: Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
        NumberAnimation { from: 0.35; to: 1; duration: Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
    }
}
