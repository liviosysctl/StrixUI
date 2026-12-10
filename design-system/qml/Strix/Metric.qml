// One number that matters, with its line over the last hour:
//   Metric { label: "Memory, ai-01"; value: "13.1"; unit: "GiB"; values: [9.8, 10.2, 11.0, 12.4, 13.1]; limit: 12
//            warning: true; note: "Over 12 GiB for 9 minutes" }
// The value is mono and the line stays muted; warning turns line and note to the warning colour, and the note says it
// in words. The line draws itself in when the metric appears.
import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property string label
    property string value
    property string unit
    /// Readings, oldest first
    property var values: []
    /// A dashed threshold; NaN for none
    property real limit: NaN
    property string note
    property bool warning: false

    readonly property color ink: warning ? Theme.warning : Theme.textMuted
    readonly property real low: Math.min(...values, isNaN(limit) ? Infinity : limit)
    readonly property real high: Math.max(...values, isNaN(limit) ? -Infinity : limit)
    function px(i) { return values.length > 1 ? i / (values.length - 1) * spark.width : 0 }
    function py(v) { return high === low ? spark.height / 2 : spark.height - 2 - (v - low) / (high - low) * (spark.height - 4) }

    implicitWidth: Math.max(200, head.implicitWidth)
    implicitHeight: head.height + 2 + figure.height + (note !== "" ? 2 + foot.implicitHeight : 0)

    Label { id: head; text: root.label; textStyle: "caption"; color: Theme.textMuted; width: parent.width; elide: Text.ElideRight }
    Row {
        id: figure
        y: head.height + 2
        spacing: 3
        Label { id: big; text: root.value; font.family: Theme.mono; font.pixelSize: 22; font.weight: Font.Medium; color: Theme.text }
        Label { text: root.unit; textStyle: "code"; color: Theme.textMuted; anchors.baseline: big.baseline }
    }
    Item {
        id: spark
        width: 104
        height: 26
        anchors { right: parent.right; bottom: figure.bottom; bottomMargin: 4 }
        // The line draws itself in from the left
        Item {
            id: reveal
            height: parent.height + 6
            y: -3
            width: 0
            clip: true
            Shape {
                width: spark.width
                height: spark.height
                y: 3
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Theme.borderStrong
                    strokeWidth: 1
                    strokeStyle: ShapePath.DashLine
                    dashPattern: [2, 3]
                    fillColor: "transparent"
                    startX: 0; startY: isNaN(root.limit) ? -10 : root.py(root.limit)
                    PathLine { x: isNaN(root.limit) ? 0 : spark.width; y: isNaN(root.limit) ? -10 : root.py(root.limit) }
                }
                ShapePath {
                    strokeColor: root.ink
                    strokeWidth: 1
                    fillColor: "transparent"
                    joinStyle: ShapePath.RoundJoin
                    capStyle: ShapePath.RoundCap
                    PathPolyline { path: root.values.map((v, i) => Qt.point(root.px(i), root.py(v))) }
                }
            }
        }
        Rectangle {
            id: end
            visible: root.values.length > 0
            width: 5; height: 5; radius: 2.5
            x: spark.width - 2.5
            y: root.values.length ? root.py(root.values[root.values.length - 1]) - 2.5 : 0
            color: root.warning ? Theme.warning : Theme.text
            opacity: 0
        }
        Component.onCompleted: draw.start()
        SequentialAnimation {
            id: draw
            NumberAnimation { target: reveal; property: "width"; from: 0; to: spark.width + 3; duration: Theme.durReveal; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { target: end; property: "opacity"; to: 1; duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        }
    }
    Label { id: foot; visible: root.note !== ""; y: figure.y + figure.height + 2; width: parent.width; text: root.note; textStyle: "caption"; color: root.warning ? Theme.warning : Theme.textFaint; wrapMode: Text.WordWrap }
}
