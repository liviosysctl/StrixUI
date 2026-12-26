// A field with the search symbol in front: app finder, clipboard history, store, settings.
//   SearchField { soft: true }      // a round groove; a line of light opens under it while it is written in
import QtQuick

TextField {
    id: root

    /// Larger and round, pressed into its plate, with a button that empties it (FieldSoft)
    property bool soft: false

    iconName: "search"
    placeholderText: "Search"
    size: soft ? Theme.control + Theme.space2 : Theme.control
    ground: soft ? "FieldSoft.qml" : ""

    Loader {
        active: root.soft
        visible: root.soft && root.text !== ""
        sourceComponent: IconButton {
            implicitWidth: Theme.space5
            iconName: "x"
            Accessible.name: "Clear"
            focusPolicy: Qt.NoFocus
            onClicked: { root.text = ""; root.field.forceActiveFocus() }
        }
    }
}
