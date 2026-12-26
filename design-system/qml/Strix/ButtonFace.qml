// What the drawings of a Button that answers in its own way (Button.effect, Button.raised) have in common: the button
// they draw, how large they want it, and its icon and words. Button makes one only where an effect is asked for.
import QtQuick

Item {
    id: face

    /// The Button: its hovered, down, text and iconName
    required property var control
    /// The size it wants: its height, its least width, and what stands beside the words
    property int tall: Theme.control + Theme.space2
    property int least: 0
    property int before: Theme.space5
    property int after: before
    property real radius: Theme.radiusMd
    property string textStyle: "label"
    /// The pointer or the keyboard is on it
    readonly property bool awake: control.enabled && (control.hovered || control.visualFocus)
    readonly property bool down: control.down

    anchors.fill: parent
}
