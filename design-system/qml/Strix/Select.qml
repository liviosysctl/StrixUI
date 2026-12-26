// One of many, to be found by typing: a branch, a project, a time zone. For two to four that are always in sight there
// is Segmented.
//   Select { iconName: "git-branch"; model: [{ text: "main", detail: "1 h ago" }, "next"]; placeholderText: "Find a branch"
//            onActivated: index => show(index) }
// Return, Space or Down opens it; one types, Up and Down walk, Return takes, Escape leaves it as it was. Where
// `currentIndex` is bound to a value it stays bound, as in Segmented.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    /// The options: words, or { text, detail }
    property var model: []
    property alias currentIndex: held.currentIndex
    property string iconName
    property string placeholderText: "Search"
    /// What the list says where nothing has what was typed
    property string emptyText: "Nothing has this in its name"
    /// The field to type in is there; without it only a list
    property bool searchable: true
    property int listWidth: 312
    readonly property bool open: list.opened
    signal activated(int index)

    readonly property var options: model.map((m, index) => ({ text: typeof m === "string" ? m : m.text, detail: m.detail ?? "", index: index }))

    function choose(index) { held.setCurrentIndex(index); list.close(); control.activated(index) }

    // Holds the index: writing it from here would end the binding of whoever set it
    T.Container { id: held; visible: false; currentIndex: 0 }

    text: options[currentIndex]?.text ?? ""
    implicitHeight: Theme.control
    implicitWidth: Math.min(listWidth, implicitContentWidth + leftPadding + rightPadding)
    leftPadding: Theme.space3
    rightPadding: Theme.space3
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : Theme.dimDisabled
    Accessible.role: Accessible.ComboBox
    Accessible.name: text

    onClicked: list.opened ? list.close() : list.open()
    Keys.onDownPressed: list.open()
    Keys.onReturnPressed: list.open()
    Keys.onEnterPressed: list.open()
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    contentItem: Item {
        implicitWidth: label.implicitWidth + Theme.space2 + chevron.width + (sign.visible ? sign.width + Theme.space2 : 0)
        Icon { id: sign; visible: control.iconName !== ""; name: control.iconName; hovered: control.hovered; color: Theme.text; anchors.verticalCenter: parent.verticalCenter }
        Label {
            id: label
            x: sign.visible ? sign.width + Theme.space2 : 0
            width: chevron.x - x - Theme.space2
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            textStyle: "label"
            elide: Text.ElideRight
        }
        Icon {
            id: chevron
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            name: "chevron-down"
            size: 14
            rotation: list.opened ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
    }

    background: Rectangle {
        radius: Theme.radiusMd
        color: control.hovered || list.opened ? Theme.fieldOver : Theme.fieldGround
        Behavior on color { ColorAnimation { duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Lit { radius: parent.radius; dust: 0; lies: control.hovered || list.opened ? 2.2 : 0.8; answers: false }
        FocusRing { target: control; hovers: true }
    }

    T.Popup {
        id: list

        readonly property var found: {
            const words = control.searchable ? field.text.trim().toLowerCase() : ""
            return words === "" ? control.options : control.options.filter(o => o.text.toLowerCase().includes(words))
        }
        onFoundChanged: rows.currentIndex = found.length > 0 ? Math.max(0, field.text === "" ? found.findIndex(o => o.index === control.currentIndex) : 0) : -1
        /// Below the field, above it where there is no room
        readonly property bool above: visible && !!T.Overlay.overlay && control.mapToItem(null, 0, control.height).y + Theme.space2 + implicitHeight + Theme.space2 > T.Overlay.overlay.height

        y: above ? -implicitHeight - Theme.space2 : control.height + Theme.space2
        width: Math.max(control.width, control.listWidth)
        // The template counts no size of its own from what it holds
        implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
        margins: Theme.space2
        padding: Theme.space2
        focus: true
        transformOrigin: above ? Item.BottomLeft : Item.TopLeft
        onAboutToShow: {
            field.text = ""
            rows.currentIndex = Math.max(0, control.currentIndex)
            rows.positionViewAtIndex(rows.currentIndex, ListView.Contain)
            if (control.searchable) field.field.forceActiveFocus(Qt.PopupFocusReason)
        }

        enter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                NumberAnimation { property: "scale"; from: 0.98; to: 1; duration: Theme.durFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            }
        }
        exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Theme.durInstant } }

        background: Surface { inset: Theme.space2 }

        contentItem: FocusScope {
            focus: true
            implicitHeight: rows.y + (list.found.length > 0 ? rows.height : none.height)

            function walk(by) { if (rows.count > 0) rows.currentIndex = Math.max(0, Math.min(rows.count - 1, rows.currentIndex + by)) }
            function take() { if (rows.currentIndex >= 0) control.choose(list.found[rows.currentIndex].index) }
            Keys.onPressed: event => {
                event.accepted = true
                if (event.key === Qt.Key_Down) walk(1)
                else if (event.key === Qt.Key_Up) walk(-1)
                else if (event.key === Qt.Key_PageDown) walk(7)
                else if (event.key === Qt.Key_PageUp) walk(-7)
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) take()
                else event.accepted = false
            }

            SearchField { id: field; visible: control.searchable; focus: visible; width: parent.width; placeholderText: control.placeholderText }
            ListView {
                id: rows
                focus: !control.searchable
                y: control.searchable ? field.height + Theme.space2 : 0
                width: parent.width
                height: Math.min(8, count) * Theme.control
                clip: true
                model: list.found
                boundsBehavior: Flickable.StopAtBounds
                highlight: Glide { }
                highlightMoveDuration: Theme.durFast
                highlightMoveVelocity: -1
                T.ScrollBar.vertical: ScrollBar { }
                delegate: ListRow {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    leftPadding: Theme.space3
                    rightPadding: Theme.space3
                    focusPolicy: Qt.NoFocus
                    text: modelData.text
                    detail: modelData.detail
                    selected: ListView.isCurrentItem
                    glide: true
                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.text
                    onHoveredChanged: if (hovered) rows.currentIndex = index
                    onClicked: control.choose(modelData.index)
                }
            }
            Label { id: none; visible: list.found.length === 0; y: rows.y; x: Theme.space3; width: parent.width - 2 * x; height: Theme.control; text: control.emptyText; color: Theme.textMuted; elide: Text.ElideRight }
        }
    }
}
