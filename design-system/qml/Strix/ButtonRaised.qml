// A Button that stands out of its plate (Button.raised): under the pointer it stands out further, pressed it glows.
// Its plate, and the credit for it: Raised.
import QtQuick

ButtonFace {
    id: face
    tall: Theme.control + Theme.space4
    before: Theme.space5 + Theme.space1
    radius: Theme.radiusMd + Theme.space1
    scale: down ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durInstant; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    Raised {
        id: plate
        anchors.fill: parent
        radius: face.radius
        over: face.awake ? 1 : 0
        hot: face.down ? 1 : 0
        Behavior on over { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        // It lights up at once and goes out slowly
        Behavior on hot { NumberAnimation { duration: face.down ? Theme.durInstant : Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    }
    ButtonWords { of: face; ink: Theme.mix(Theme.text, Theme.inkOnLight, plate.hot); sign: face.down ? Theme.inkOnLight : Theme.text }
}
