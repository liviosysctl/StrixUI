// The theme picker: the albums as a row of slanted cards, the one that is looked at wide in the
// middle with its lens. Under them a tray: the plates of that album, the name of the plate and who
// made it, whether the plate is kept, dark or light, and the button that applies. Leafing
// changes nothing on the desktop; a press on the middle card, the button or Enter applies, and
// applied() names the album, the plate and the point the new plate spreads from.
// Left and Right leaf through the albums, Up and Down through the plates, K keeps, L changes
// between the dark and the light variant, Escape closes.
//   AlbumPicker { anchors.fill: parent; kept: cycle.kept; nextIn: cycle.remaining
//       onApplied: (album, plate, from) => engine.show(album, plate); onClosed: picker.close() }
import QtQuick

FocusScope {
    id: root

    /// The album and the plate that are looked at
    property string album: Theme.album
    property string plate: Theme.plate
    /// The plate on the desktop is kept: it does not change by itself
    property bool kept: false
    /// Seconds until the next plate comes, or until the next turn while the plate is kept
    property int nextIn: 0
    signal applied(string album, string plate, point from)
    signal keptToggled(bool kept)
    /// dark or light was asked for; the shell tells the engine
    signal variantChosen(string variant)
    signal closed()

    readonly property int at: Math.max(0, Theme.albumOrder.indexOf(album))
    /// The card that stands in the middle, in between while the row glides. Every card takes its place and
    /// its width from this one number, so they move as one however fast one leafs
    property real place: at
    Behavior on place { SmoothedAnimation { velocity: -1; duration: Theme.durSlow } }
    readonly property var plates: Theme.albums[album] ? Theme.albums[album].plates : []
    readonly property int plateAt: Math.max(0, plates.findIndex(p => p.id === root.plate))
    readonly property bool inUse: album === Theme.album && plate === Theme.plate

    function look(a) {
        const n = Theme.albumOrder.length
        album = Theme.albumOrder[((a % n) + n) % n]
        plate = album === Theme.album ? Theme.plate : Theme.albums[album].plates[0].id
    }
    function leaf(by) { plate = plates[(plateAt + by + plates.length) % plates.length].id }
    function apply(from) { if (inUse) closed(); else applied(album, plate, from) }

    focus: true
    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Left) look(at - 1)
        else if (e.key === Qt.Key_Right) look(at + 1)
        else if (e.key === Qt.Key_Up) leaf(-1)
        else if (e.key === Qt.Key_Down) leaf(1)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) apply(Qt.point(width / 2, height / 2))
        else if (e.key === Qt.Key_K) keptToggled(!kept)
        else if (e.key === Qt.Key_L) variantChosen(Theme.variant === "light" ? "dark" : "light")
        else if (e.key === Qt.Key_Escape) closed()
        else return
        e.accepted = true
    }

    /// The point stands on a card or on the tray
    function taken(x, y) {
        const on = item => item.contains(item.mapFromItem(root, x, y))
        for (let i = 0; i < cards.count; i++) if (on(cards.itemAt(i))) return true
        return on(tray)
    }

    // A press beside the picker closes it. The cards and the tray let a press through to here
    TapHandler { onTapped: at => { if (!root.taken(at.position.x, at.position.y)) root.closed() } }

    // The albums: the row glides so the card that is looked at stands in the middle, over the others
    Item {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(Theme.space7, (parent.height - 330 - Theme.space5 - tray.height - Theme.space5 - Theme.control) / 2)
        width: parent.width
        height: 330
        Repeater {
            id: cards
            model: Theme.albumOrder
            SlantCard {
                required property string modelData
                required property int index
                readonly property var shown: Theme.plateOf(modelData, index === root.at ? root.plate : modelData === Theme.album ? Theme.plate : "")
                /// How far it stands to the right of the middle, in cards
                readonly property real off: index - root.place
                x: (row.width - wide) / 2 + off * (narrow + Theme.space3 - skew) + Math.max(0, Math.min(1, off)) * (wide - narrow)
                z: lift
                lift: Math.max(0, 1 - Math.abs(off))
                anchors.verticalCenter: parent.verticalCenter
                source: Theme.plateFile(modelData, shown.id)
                name: Theme.albums[modelData].name
                caption: Theme.albums[modelData].plates.length + " plates"
                accent: shown.accent || Theme.accent
                lens: Theme.lensFollows ? Qt.point(shown.lens[0], shown.lens[1]) : Qt.point(0.5, 0.5)
                onClicked: index === root.at ? root.apply(mapToItem(root, width / 2, height / 2)) : root.look(index)
            }
        }
    }

    Surface {
        id: tray
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: row.bottom
        anchors.topMargin: Theme.space5
        width: Math.min(parent.width - 2 * Theme.space5, 880)
        height: col.implicitHeight + 2 * inset
        inset: Theme.space3
        stage: true
        Column {
            id: col
            x: tray.inset
            y: tray.inset
            width: parent.width - 2 * tray.inset
            spacing: Theme.space3
            // The plates of every album are there from the start: none is empty when one leafs to it
            Item {
                width: parent.width
                height: 40 + Theme.space2
                Repeater {
                    model: Theme.albumOrder
                    Row {
                        id: strip
                        required property string modelData
                        readonly property bool shown: modelData === root.album
                        spacing: Theme.space2 - 2
                        enabled: shown
                        opacity: shown ? 1 : 0
                        visible: opacity > 0
                        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                        Repeater {
                            model: Theme.albums[strip.modelData].plates
                            PlateThumb {
                                required property var modelData
                                source: Theme.plateFile(strip.modelData, modelData.id)
                                accent: modelData.accent || Theme.accent
                                chosen: strip.shown && modelData.id === root.plate
                                current: strip.modelData === Theme.album && modelData.id === Theme.plate
                                onClicked: root.plate = modelData.id
                            }
                        }
                    }
                }
            }
            Item {
                width: parent.width
                height: title.height
                Label { id: title; text: root.plates.length ? root.plates[root.plateAt].title : ""; textStyle: "subtitle" }
                Label { anchors.left: title.right; anchors.leftMargin: Theme.space3; anchors.baseline: title.baseline; text: root.plates.length ? root.plates[root.plateAt].short : ""; textStyle: "caption"; color: Theme.textMuted }
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: title.verticalCenter
                    spacing: Theme.space2
                    // The two colours the plate brings
                    Repeater {
                        model: root.plates.length ? [root.plates[root.plateAt].accent, root.plates[root.plateAt].second].filter(c => c) : []
                        Dot {
                            required property color modelData
                            anchors.verticalCenter: parent.verticalCenter
                            width: Theme.space2 + 2
                            height: width
                            color: modelData
                        }
                    }
                    Label { leftPadding: Theme.space1; text: (root.plateAt + 1) + " of " + root.plates.length; textStyle: "caption"; color: Theme.textMuted }
                }
            }
            Rectangle { width: parent.width; height: Theme.lineHair; color: Theme.alpha(Theme.text, 0.1) }
            Item {
                width: parent.width
                height: Theme.control + Theme.space2
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.space5
                    Row {
                        spacing: Theme.space3
                        anchors.verticalCenter: parent.verticalCenter
                        Switch { anchors.verticalCenter: parent.verticalCenter; checked: root.kept; onToggled: root.keptToggled(checked) }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            Label { text: "Keep this plate"; textStyle: "label" }
                            Label {
                                readonly property string time: Math.floor(root.nextIn / 60) + ":" + String(root.nextIn % 60).padStart(2, "0")
                                text: root.kept ? "It stays until you turn this off" : "Next plate in " + time
                                textStyle: "caption"
                                color: Theme.textMuted
                            }
                        }
                    }
                    Segmented {
                        anchors.verticalCenter: parent.verticalCenter
                        model: ["Dark", "Light"]
                        currentIndex: Theme.variant === "light" ? 1 : 0
                        onActivated: (i) => root.variantChosen(i === 1 ? "light" : "dark")
                    }
                }
                Button {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    variant: "primary"
                    enabled: !root.inUse
                    text: root.inUse ? "In use" : root.album === Theme.album ? "Use this plate" : "Apply " + Theme.albums[root.album].name
                    onClicked: root.apply(mapToItem(root, width / 2, height / 2))
                }
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: tray.bottom
        anchors.topMargin: Theme.space4
        spacing: Theme.space5
        Repeater {
            model: [["Left Right", "Album"], ["Up Down", "Plate"], ["Return", "Apply"], ["K", "Keep"], ["L", "Light or dark"], ["Escape", "Close"]]
            Row {
                required property var modelData
                spacing: Theme.space2
                KeyCaps { keys: modelData[0] }
                Label { anchors.verticalCenter: parent.verticalCenter; text: modelData[1]; textStyle: "caption"; color: Theme.textMuted }
            }
        }
    }
}
