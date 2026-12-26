// After an effect From Uiverse.io by mrhyddenn - https://uiverse.io/mrhyddenn/slippery-bear-64
// MIT License, Copyright (c) mrhyddenn
// The mark of a CheckBox { mark: "drawn" }: the square runs away along its own line, and then the check is drawn.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    required property var control
    /// 0 the square, 1 the check. The square goes first: it takes the first two thirds
    property real way: control.checked ? 1 : 0
    Behavior on way { NumberAnimation { duration: Theme.durSlow } }
    readonly property color ink: Theme.mix(Theme.mix(Theme.surface, Theme.text, 0.55), Theme.accentText, near)
    property real near: control.checked || control.hovered || control.visualFocus ? 1 : 0
    Behavior on near { NumberAnimation { duration: Theme.durFast } }
    scale: control.down ? 0.88 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

    component Line: ShapePath {
        strokeColor: root.ink
        strokeWidth: 1.5
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
    }
    component Tick: Line {
        startX: 1; startY: 9
        // Its first step lies where the square was
        trim.start: 0.09
        trim.end: Math.max(trim.start, Math.min(1, (root.way - 0.4) / 0.6))
        PathLine { x: 7; y: 14 }
        PathLine { x: 15; y: 4 }
    }
    Shape {
        width: 18
        height: 18
        scale: root.width / 18
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        // Its shine: the same line, wider and faint
        Tick { strokeWidth: 6; strokeColor: Theme.alpha(Theme.accentText, root.way > 0.4 ? 0.06 : 0) }
        Tick { strokeWidth: 3.6; strokeColor: Theme.alpha(Theme.accentText, root.way > 0.4 ? 0.10 : 0) }
        Line {
            strokeColor: Theme.alpha(root.ink, root.way < 0.7 ? root.ink.a : 0)
            trim.start: Math.min(1, root.way / 0.7)
            PathSvg { path: "M1 9V3.5C1 2 2 1 3.5 1h11C16 1 17 2 17 3.5v11c0 1.5-1 2.5-2.5 2.5h-11C2 17 1 16 1 14.5Z" }
        }
        Tick { strokeWidth: 1.7; strokeColor: Theme.alpha(Theme.accentText, root.way > 0.45 ? 1 : 0) }
    }
}
