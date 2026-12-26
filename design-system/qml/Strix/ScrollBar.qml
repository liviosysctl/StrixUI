// Where one is in something longer than its window, and a handle to pull. Faint until it is moved or the
// pointer comes near.
//   ListView { T.ScrollBar.vertical: ScrollBar { } }                      // import QtQuick.Templates as T
//   ScrollBar { orientation: Qt.Horizontal; size: 0.4; position: 0.2 }    // by itself, for what moves on its own
import QtQuick
import QtQuick.Templates as T

T.ScrollBar {
    id: control

    readonly property bool upright: orientation === Qt.Vertical

    implicitWidth: upright ? Theme.space3 : 0
    implicitHeight: upright ? 0 : Theme.space3
    padding: Theme.space1
    minimumSize: Math.min(1, Theme.space6 / Math.max(1, upright ? height : width))
    visible: size < 1

    contentItem: Rectangle {
        radius: Theme.radiusPill
        color: Theme.text
        opacity: control.pressed || control.hovered ? 0.5 : control.active ? 0.28 : 0.12
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
    }
}
