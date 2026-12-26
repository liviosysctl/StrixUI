// Where one is, and the way back: every part before the last can be pressed. Too long for its place, the parts in
// the middle fold into one that leads to the last of them.
//   Path { model: ["Git", "strix-plan", "docs"]; onActivated: index => goTo(index) }
// Qt Quick has a Path of its own, for a PathView: a file that needs that one imports QtQuick a second time by a name.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T

Item {
    id: root

    /// The names, from the outside in; the last one is where one is
    property var model: []
    signal activated(int index)

    readonly property real between: 14 + 2 * Theme.space1
    /// How wide a name is. It asks for the font too: the answer changes when that comes
    function wide(text) { return (metrics.font.family, metrics.advanceWidth(text)) + between }
    /// The first part after the fold; 1 where nothing is folded
    readonly property int from: {
        const n = model.length
        let room = width - (n > 0 ? wide(model[0]) + wide(model[n - 1]) : 0)
        for (let i = n - 2; i >= 1; i--) {
            room -= wide(model[i])
            if (room < (i > 1 ? wide("…") : 0)) return i + 1
        }
        return 1
    }
    readonly property var shown: model.map((text, index) => ({ text: text, index: index }))
        .filter(p => p.index === 0 || p.index >= from)
        .reduce((out, p) => out.concat(p.index === from && from > 1 ? [{ text: "…", index: from - 1 }, p] : [p]), [])

    implicitWidth: model.reduce((sum, t) => sum + wide(t), 0)
    implicitHeight: Theme.styles.body.lineHeight

    FontMetrics { id: metrics; font.family: Theme.styles.body.family; font.pixelSize: Theme.styles.body.pixelSize }

    Row {
        height: parent.height
        spacing: Theme.space1
        Repeater {
            model: root.shown
            Row {
                id: part
                required property var modelData
                required property int index
                readonly property bool last: index === root.shown.length - 1
                height: root.height
                spacing: Theme.space1
                Icon { visible: part.index > 0; name: "chevron-right"; size: 14; color: Theme.textFaint; anchors.verticalCenter: parent.verticalCenter }
                T.AbstractButton {
                    id: press
                    enabled: !part.last
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: name.implicitWidth
                    // The last one gives way where there is no room for it
                    width: part.last ? Math.min(implicitWidth, Math.max(0, root.width - part.x - x)) : implicitWidth
                    // As high as every control, though the line is lower
                    implicitHeight: Theme.control
                    hoverEnabled: true
                    focusPolicy: Qt.StrongFocus
                    Accessible.name: part.modelData.text
                    onClicked: root.activated(part.modelData.index)
                    HoverHandler { cursorShape: part.last ? Qt.ArrowCursor : Qt.PointingHandCursor }
                    contentItem: Label {
                        id: name
                        text: part.modelData.text
                        elide: Text.ElideRight
                        color: press.hovered && press.enabled ? Theme.text : Theme.textMuted
                        Behavior on color { ColorAnimation { duration: Theme.durFast } }
                    }
                    background: Item { FocusRing { target: press; targetRadius: Theme.radiusSm } }
                }
            }
        }
    }
}
