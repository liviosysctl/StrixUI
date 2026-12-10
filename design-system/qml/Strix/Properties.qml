// The facts of one thing in a column that lines up: label beside value, no frame. A heading starts a group.
//   Properties { model: [{ heading: "Instance" }, { label: "Role", value: "Forgejo" }, { label: "Address", value: "192.0.2.20", mono: true }] }
pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    /// Entries in order: { heading } or { label, value, mono }
    property var model: []
    readonly property real labelWidth: {
        let w = 0
        for (const e of model) if (e.label) w = Math.max(w, metrics.advanceWidth(e.label))
        return Math.ceil(w)
    }

    implicitWidth: 360
    implicitHeight: col.implicitHeight

    FontMetrics { id: metrics; font.family: Theme.sans; font.pixelSize: Theme.styles.body.pixelSize }

    Column {
        id: col
        width: root.width
        spacing: 6
        Repeater {
            model: root.model
            Loader {
                id: entry
                required property var modelData
                required property int index
                width: root.width
                sourceComponent: entry.modelData.heading ? heading : pair
                Component {
                    id: heading
                    Column {
                        topPadding: entry.index > 0 ? Theme.space3 - col.spacing : 0
                        spacing: Theme.space1
                        Label { text: entry.modelData.heading; textStyle: "caption"; font.weight: Font.DemiBold; color: Theme.textMuted }
                        Rectangle { width: root.width; height: Theme.lineHair; color: Theme.border }
                    }
                }
                Component {
                    id: pair
                    Row {
                        spacing: Theme.space5
                        Label { width: root.labelWidth; text: entry.modelData.label; color: Theme.textMuted }
                        Label {
                            width: root.width - root.labelWidth - parent.spacing
                            text: entry.modelData.value
                            textStyle: entry.modelData.mono ? "code" : "body"
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        }
                    }
                }
            }
        }
    }
}
