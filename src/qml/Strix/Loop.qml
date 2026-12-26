// One round after another, for what waits or runs: `way` goes from 0 to 1 and begins again. It lies in what it moves
// and hands its way to a shader, so nothing is worked out per frame.
//   Loop { id: loop; running: root.running; duration: 2 * Theme.durLoop }    ShaderEffect { property real way: loop.way }
// It holds while nobody can see it: hidden, scrolled out of its window or of what clips it. Told to stop it ends its
// round first and rests at its end, which is its beginning; under reduced motion it stands there from the start. So
// what it moves is drawn to look finished at 0.
import QtQuick

Item {
    id: root

    property bool running: true
    property int duration: Theme.durLoop
    property real way: 0
    /// How it goes round; at one speed, if not told otherwise
    property alias easing: turning.easing
    /// How far outside of the window it already runs
    property real margin: 80
    /// It moves at this moment
    readonly property bool moves: turning.running && !turning.paused

    /// Whether what it lies in can be seen. Every place on the way up is read here, so this is found out again when
    /// something on that way is moved, and never otherwise
    readonly property bool seen: {
        const window = root.Window.window
        if (!parent || !visible || !window || !window.visible || root.Window.visibility === Window.Minimized) return false
        let left = 0, top = 0, item = parent
        const wide = item.width, high = item.height, out = (w, h) => left > w + margin || top > h + margin || left + wide < -margin || top + high < -margin
        while (item.parent) {
            left += item.x
            top += item.y
            item = item.parent
            if (item.clip && out(item.width, item.height)) return false
        }
        return !out(window.width, window.height)
    }

    anchors.fill: parent
    Accessible.ignored: true

    NumberAnimation {
        id: turning
        target: root
        property: "way"
        from: 0; to: 1
        duration: root.duration
        loops: Animation.Infinite
        alwaysRunToEnd: !Theme.reducedMotion
        running: root.running && !Theme.reducedMotion
        paused: running && !root.seen
        // Also when it was cut short, as less motion does it
        onStopped: root.way = 0
    }
}
