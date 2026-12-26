// After an effect From Uiverse.io by SelfMadeSystem - https://uiverse.io/SelfMadeSystem/green-bobcat-29
// MIT License, Copyright (c) SelfMadeSystem (SelfMadeSystem)
// The mark of a CheckBox { mark: "folded" }: one line that goes around the square and on into the check. What is seen
// is a piece of it, which moves along and grows short.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    required property var control
    /// 0 the square, 1 the check
    property real way: control.checked ? 1 : 0
    Behavior on way { NumberAnimation { duration: Theme.durFlip; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }
    property real near: control.checked || control.hovered || control.visualFocus ? 1 : 0
    Behavior on near { NumberAnimation { duration: Theme.durFast } }
    scale: control.down ? 0.88 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    component Line: ShapePath {
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        trim.start: 0.4561 * root.way
        trim.end: 0.4191 + 0.1596 * root.way
        PathSvg { path: "M0 16V56A8 8 90 0 0 8 64H56A8 8 90 0 0 64 56V8A8 8 90 0 0 56 0H8A8 8 90 0 0 0 8V16L32 48L64 16V8A8 8 90 0 0 56 0H8A8 8 90 0 0 0 8V56A8 8 90 0 0 8 64H56A8 8 90 0 0 64 56V16" }
    }
    Shape {
        x: 1
        y: 1
        width: 64
        height: 64
        scale: (root.width - 2) / 64
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        // Its shine: the same line, wider and faint
        Line { strokeWidth: 21; strokeColor: Theme.alpha(Theme.accentText, 0.06 * root.way) }
        Line { strokeWidth: 12; strokeColor: Theme.alpha(Theme.accentText, 0.10 * root.way) }
        Line { strokeWidth: 5; strokeColor: Theme.mix(Theme.mix(Theme.surface, Theme.text, 0.55), Theme.accentText, root.near) }
    }
}
