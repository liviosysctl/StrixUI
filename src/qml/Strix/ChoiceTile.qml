// After an effect From Uiverse.io by Awais142 - https://uiverse.io/Awais142/wise-robin-67
// MIT License, Copyright (c) Awais142 (Awais Akbar)
// One of a few things to choose from, as a tile with its symbol. Under the pointer its edge is lit and a line grows
// along its foot; chosen it rises, the light lies on it and a small moon comes up in its corner. Several stand in a
// row, and one or many can be chosen:
//   Row { spacing: Theme.space3
//       ChoiceTile { iconName: "terminal"; text: "Terminal"; note: "Ghostty"; checked: true }
//       ChoiceTile { iconName: "globe"; text: "Browser"; note: "Zen" } }
//   ChoiceTile { autoExclusive: true; … }      // only one of the row
// Left and Right go to its neighbours. Leave space-2 free over the row: that far they rise.
import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    property string iconName
    /// A second, quiet line
    property string note

    property real near: enabled && (hovered || visualFocus) || checked ? 1 : 0
    property real full: checked ? 1 : 0
    Behavior on near { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    Behavior on full { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut } }

    checkable: true
    implicitWidth: Math.max(112, words.implicitWidth + 2 * Theme.space3)
    implicitHeight: 4 * Theme.control
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    Accessible.role: autoExclusive ? Accessible.RadioButton : Accessible.CheckBox
    Accessible.name: note ? text + ", " + note : text
    Accessible.checkable: true
    Accessible.checked: checked

    /// To the next tile of the same row
    function go(by) {
        const all = Array.from(parent.children).filter(c => c.go !== undefined && c.enabled && c.visible), next = all[all.indexOf(control) + by]
        if (next) next.forceActiveFocus(Qt.TabFocusReason)
        return !!next
    }
    Keys.onLeftPressed: event => event.accepted = go(-1)
    Keys.onRightPressed: event => event.accepted = go(1)

    contentItem: Item {
        // What is drawn rises inside: the place that is pressed stays
        Item {
            id: tile
            width: parent.width
            height: parent.height
            y: -Theme.space2 * control.full
            scale: control.down ? 0.97 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

            ShaderEffect {
                anchors.fill: parent
                anchors.margins: -air
                property size size: Qt.size(tile.width, tile.height)
                property real air: Theme.space7
                property real radius: Theme.radiusLg
                property real near: control.near
                property real full: control.full
                property real inset: Theme.space3
                property vector2d fall: Qt.vector2d(LightFall.x, LightFall.y)
                property color ink: Theme.accentText
                property color high: LightFall.clayNear
                property color low: LightFall.clayFar
                property color hair: Theme.rowLine
                fragmentShader: Qt.resolvedUrl("choice.frag.qsb")
            }
            Icon {
                id: sign
                anchors.horizontalCenter: parent.horizontalCenter
                y: Theme.space4
                size: 30
                stroke: 1.5
                name: control.iconName
                hovered: control.hovered
                tinted: false
                color: control.checked ? Theme.accentText : control.hovered || control.visualFocus ? Theme.light : Theme.textMuted
            }
            Column {
                id: words
                anchors.horizontalCenter: parent.horizontalCenter
                y: sign.y + sign.height + Theme.space3
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: control.text; textStyle: "label" }
                Label { anchors.horizontalCenter: parent.horizontalCenter; visible: text !== ""; text: control.note; textStyle: "caption"; color: Theme.textFaint }
            }
            Phase {
                x: parent.width - width - Theme.space3 + 2
                y: Theme.space3 - 2
                width: 14
                height: width
                full: 1
                glow: 0.6
                scale: control.checked ? 1 : 0
                visible: scale > 0
                Behavior on scale { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
            }
            FocusRing { target: control; targetRadius: Theme.radiusLg }
        }
    }
}
