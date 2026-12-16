// One widget of the desktop: a plate that holds what its kind shows, drawn for what it means (a dial
// for a timer, a battery for the battery), not a list of bars under a title. It knows the cells it
// covers on a WidgetGrid (cols, rows) and from them its shape, so a kind lays itself out anew as it
// is pulled larger or smaller: small (up to 2 by 2 cells), wide (3 or more across, up to 2 high),
// tall (up to 2 across, 3 or more high) and large. While the grid is arranged its body is still,
// so a drag moves the widget and nothing in it.
//   Widget { id: w; Label { text: w.shape === "small" ? "25:00" : "25:00 left" } }
import QtQuick

Surface {
    id: root

    /// The cells it covers: the grid sets them, also while the widget is being pulled
    property int cols: 4
    property int rows: 2
    readonly property string shape: cols < 3 ? (rows < 3 ? "small" : "tall") : (rows < 3 ? "wide" : "large")
    /// The grid it stands on is being arranged
    property bool arranging: false
    /// Room between the edge of the plate and the body; 0 lets a picture run to the edge
    property real padding: Theme.space4
    default property alias body: body.data

    implicitWidth: cols * (Theme.gridCell + Theme.space2) - Theme.space2
    implicitHeight: rows * (Theme.gridCell + Theme.space2) - Theme.space2
    borderColor: arranging ? Theme.alpha(Theme.accent, 0.6) : Theme.glassEdge

    Item {
        id: body
        x: root.padding
        y: root.padding
        width: parent.width - 2 * root.padding
        height: parent.height - 2 * root.padding
        enabled: !root.arranging
        opacity: root.arranging ? 0.5 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }
}
