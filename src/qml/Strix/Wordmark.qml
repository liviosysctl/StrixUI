// The wordmark, optionally with the lozenge rule and the motto under it.
import QtQuick

Column {
    id: root

    property string name: "Strix"
    property string motto: "nocte vigilat"
    /// The text style of the name: "emblem", or "display" where it stands alone
    property string size: "emblem"

    spacing: 2

    Label { id: mark; anchors.horizontalCenter: parent.horizontalCenter; text: root.name; textStyle: root.size; }
    Rule { visible: root.motto !== ""; width: Math.max(mark.implicitWidth, motto.implicitWidth); anchors.horizontalCenter: parent.horizontalCenter }
    Label { id: motto; visible: root.motto !== ""; anchors.horizontalCenter: parent.horizontalCenter; text: root.motto; textStyle: "motto"; color: Theme.textMuted }
}
