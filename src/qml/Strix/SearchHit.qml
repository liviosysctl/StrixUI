// One hit of a search inside an app, on one line: symbol, the name with the matched letters bold,
// and at the right where it lives, what Enter does or its keys.
// kind "command" writes the name as a shell line with "$ " in front.
import QtQuick
import QtQuick.Templates as T

T.ItemDelegate {
    id: control

    // The hand over what can be pressed, as on every clickable part of the shell
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    property string iconName
    /// Indices of the matched characters in text.
    property var hits: []
    /// Breadcrumbs: ["Settings", "Display"]
    property var path: []
    property string kind: "app"
    /// Keys of the action, or the word for what Enter does ("Open").
    property string keys
    property string enterText
    property bool selected: highlighted
    /// The selected look comes from a Glide that moves between the rows
    property bool glide: false
    readonly property bool lit: hovered || selected
    // The chosen hit shows its keys being pressed
    onSelectedChanged: if (selected) caps.strike()

    function marked(t, h) {
        const esc = s => s.replace(/&/g, "&amp;").replace(/</g, "&lt;")
        let out = ""
        for (let i = 0; i < t.length; i++) out += h.indexOf(i) >= 0 ? "<b>" + esc(t[i]) + "</b>" : esc(t[i])
        return out
    }

    implicitWidth: 552
    implicitHeight: 42
    leftPadding: 20
    rightPadding: 20
    hoverEnabled: true

    contentItem: Item {
        Icon { id: sign; name: control.iconName; hovered: control.lit; color: control.lit ? Theme.text : Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
        Label {
            id: title
            anchors { left: sign.right; leftMargin: Theme.space3 + 2; verticalCenter: parent.verticalCenter }
            width: Math.min(implicitWidth, (parent.width - x) * (control.path.length > 0 ? 0.7 : 1))
            textFormat: Text.StyledText
            text: (control.kind === "command" ? "<font color='" + Theme.accentText + "'>$ </font>" : "") + control.marked(control.text, control.hits)
            color: control.lit ? Theme.text : Theme.alpha(Theme.text, 0.86)
            elide: Text.ElideRight
        }
        Label {
            anchors { left: title.right; leftMargin: Theme.space5; right: tail.left; rightMargin: tail.width > 0 ? Theme.space4 : 0; verticalCenter: parent.verticalCenter }
            horizontalAlignment: Text.AlignRight
            text: control.path.join("  ›  ")
            textStyle: "caption"
            color: control.lit ? Theme.textMuted : Theme.alpha(Theme.textMuted, 0.75)
            elide: Text.ElideRight
        }
        Row {
            id: tail
            spacing: Theme.space2
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            Label { visible: control.enterText !== "" && control.selected; text: control.enterText; textStyle: "micro"; color: Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
            KeyCaps { id: caps; keys: control.keys; ink: control.selected ? Theme.text : Theme.textFaint; anchors.verticalCenter: parent.verticalCenter }
        }
    }

    leftInset: Theme.space2
    rightInset: Theme.space2
    background: Rectangle {
        radius: Theme.radiusMd
        color: control.lit && !(control.glide && control.selected) ? Theme.chosen : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
        // A press nearby runs past it
        Echo { radius: parent.radius }
        Lit { visible: control.selected && !control.glide; radius: Theme.radiusMd; lies: 1.7; dust: 1.4; answers: false; ink: LightFall.glow }
    }
}
