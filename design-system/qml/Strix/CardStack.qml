// A few cards behind each other, the front one in the light: a press on one behind brings it forward, and the
// others close the gap. Under the pointer they come apart a little.
//   CardStack { model: [{ title: "Film", text: "Tonight, living room", detail: "21:30" }]
//               onActivated: index => calendar.open(index) }
// `front` is the card that lies in front. A press on it, or Return, is `activated`. Keys: Up and Down go through the
// cards. For three to five; more are a list.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T

T.Control {
    id: root

    /// { title, text, detail }: what it is, a line about it, and small at the right a time or a figure
    property var model: []
    property int front: 0
    signal activated(int index)

    /// The cards from the back to the front. The one brought forward goes to the end
    property var order: []
    function settle() {
        const all = [...Array(model.length).keys()], known = order.filter(i => i < model.length)
        const kept = known.concat(all.filter(i => !known.includes(i)).reverse()).filter(i => i !== front)
        order = front >= 0 && front < model.length ? kept.concat([front]) : kept
    }
    onModelChanged: { order = []; settle() }
    onFrontChanged: settle()
    Component.onCompleted: settle()

    readonly property int cardHeight: 78
    readonly property int corner: Theme.radiusMd + Theme.space1
    /// From one card to the next. Where there is room more of a card behind shows, with the line about it
    readonly property real step: model.length > 1 ? Math.max(0, Math.min(58, (height - cardHeight) / (model.length - 1))) : 0

    implicitWidth: 280
    implicitHeight: cardHeight + Math.max(0, model.length - 1) * Theme.control
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true

    Keys.onUpPressed: if (order.length > 1) front = order[0]
    Keys.onDownPressed: if (order.length > 1) { const behind = order.slice(0, -1); order = [front].concat(behind); front = behind[behind.length - 1] }
    Keys.onReturnPressed: if (front >= 0) root.activated(front)
    Keys.onSpacePressed: if (front >= 0) root.activated(front)

    Accessible.role: Accessible.List
    Accessible.name: model[front] ? model[front].title : ""

    contentItem: Item {
        Repeater {
            model: root.model
            T.AbstractButton {
                id: card
                required property var modelData
                required property int index
                /// Its place in the pile: 0 lies in front
                readonly property int behind: root.order.length - 1 - Math.max(0, root.order.indexOf(index))
                readonly property bool first: behind === 0
                readonly property color ink: first ? Theme.inkOnLight : Theme.text

                width: root.width
                height: root.cardHeight
                y: Math.round((root.height - root.cardHeight - (root.model.length - 1) * root.step) / 2) + (root.model.length - 1 - behind) * root.step - (root.hovered && !first ? behind * 2 : 0)
                scale: 1 - behind * (root.hovered ? 0.04 : 0.05)
                z: -behind
                Behavior on y { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
                Behavior on scale { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeSpring } }
                transformOrigin: Item.Top
                focusPolicy: Qt.NoFocus
                hoverEnabled: true
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                onClicked: { root.forceActiveFocus(Qt.MouseFocusReason); if (first) root.activated(index); else root.front = index }

                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.title + ", " + (modelData.text || "") + " " + (modelData.detail || "")

                background: Item {
                    // It darkens the one behind it
                    RectangularShadow {
                        anchors.fill: parent
                        radius: root.corner
                        offset.y: -Theme.space2
                        blur: Theme.space5
                        color: Qt.rgba(0, 0, 0, 0.45)
                    }
                    Surface {
                        anchors.fill: parent
                        elevation: "none"
                        radius: root.corner
                        tint: Theme.mix(Theme.surface, Theme.text, card.hovered ? 0.10 : 0.06)
                    }
                    // The one in front lies in the light
                    Rectangle {
                        anchors.fill: parent
                        radius: root.corner
                        opacity: card.first ? 1 : 0
                        visible: opacity > 0
                        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Theme.mix(Theme.light, Theme.lightDusk, 0.18) }
                            GradientStop { position: 1; color: Theme.light }
                        }
                    }
                }
                contentItem: Item {
                    Label { id: detail; anchors { right: parent.right; rightMargin: Theme.space4 - 2 } y: Theme.space3 - 1; text: card.modelData.detail || ""; color: card.ink }
                    Label { x: Theme.space4 - 2; y: Theme.space3 - 1; width: detail.x - x - Theme.space2; text: card.modelData.title; textStyle: "heading"; color: card.ink; elide: Text.ElideRight }
                    Label { x: Theme.space4 - 2; y: Theme.space3 - 1 + Theme.styles.heading.lineHeight; width: parent.width - 2 * x; text: card.modelData.text || ""; textStyle: "caption"; color: Theme.alpha(card.ink, 0.75); elide: Text.ElideRight }
                }
            }
        }
    }

    background: Item { FocusRing { target: root; targetRadius: root.corner } }
}
