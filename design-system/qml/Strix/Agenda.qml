// What comes, day by day: appointments, the timetable, planned work.
//   Agenda {
//       now: "10:40"
//       days: [{ title: "Today", note: "Thursday 10 December", events: [
//           { time: "08:00", title: "Pitch rehearsal", note: "School", color: Theme.chart2, past: true },
//           { time: "13:30", title: "Backup check hv-01", note: "Homelab", color: Theme.chart3 } ] }]
//       onActivated: (event) => open(event)
//   }
// Calendars take chart-2 to chart-5 and keep their name beside the mark, so the colour never says it alone; chart-1,
// the accent, is kept for now. Now is one accent line between the event before and the one after.
pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    /// Days in order: { title, note, events: [{ time, title, note, color, past, allDay, readOnly }] }
    property var days: []
    /// The time of now as HH:MM on the first day; "" for none
    property string now
    signal activated(var event)

    implicitWidth: 420
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: root.width
        spacing: Theme.space4
        Repeater {
            model: root.days
            Column {
                id: day
                required property var modelData
                required property int index
                readonly property var events: modelData.events ?? []
                readonly property int nowAt: {
                    if (day.index !== 0 || root.now === "") return -1
                    const i = day.events.findIndex(e => !e.allDay && e.time > root.now)
                    return i < 0 ? day.events.length : i
                }
                width: root.width
                spacing: 0

                Row {
                    leftPadding: Theme.space2
                    bottomPadding: Theme.space1
                    spacing: Theme.space2
                    Label { id: date; text: day.modelData.title; textStyle: "aside" }
                    Label { text: day.modelData.note ?? ""; textStyle: "caption"; color: Theme.textFaint; anchors.baseline: date.baseline }
                }

                Repeater {
                    model: day.events.length + (day.nowAt >= 0 ? 1 : 0)
                    Loader {
                        id: slot
                        required property int index
                        readonly property bool isNow: slot.index === day.nowAt
                        readonly property var event: isNow ? null : day.events[day.nowAt >= 0 && slot.index > day.nowAt ? slot.index - 1 : slot.index]
                        width: day.width
                        sourceComponent: slot.isNow ? nowLine : row
                        Component {
                            id: nowLine
                            Item {
                                width: day.width
                                height: Theme.space3
                                Label { x: Theme.space2; width: 44; anchors.verticalCenter: parent.verticalCenter; text: root.now; font.family: Theme.mono; font.pixelSize: 11; font.weight: Font.Medium; color: Theme.accentText }
                                Rectangle { x: Theme.space2 + 44 + Theme.space2; width: parent.width - x - Theme.space2; height: Theme.lineHair; anchors.verticalCenter: parent.verticalCenter; color: Theme.accent }
                                Rectangle { x: Theme.space2 + 44 + Theme.space2 - 3; width: 5; height: 5; radius: 2.5; anchors.verticalCenter: parent.verticalCenter; color: Theme.accent }
                            }
                        }
                        Component {
                            id: row
                            Item {
                                id: it
                                readonly property var e: slot.event
                                width: day.width
                                height: Theme.control
                                HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: root.activated(it.e) }
                                Rectangle {
                                    anchors.fill: parent
                                    radius: Theme.radiusMd
                                    color: hover.hovered ? Theme.surfaceRaised : "transparent"
                                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                                    Echo { }
                                }
                                Label {
                                    x: Theme.space2
                                    width: 44
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: it.e.allDay ? "All day" : it.e.time
                                    textStyle: it.e.allDay ? "caption" : "code"
                                    color: it.e.past ? Theme.textFaint : Theme.textMuted
                                }
                                Rectangle {
                                    id: mark
                                    x: Theme.space2 + 44 + Theme.space2
                                    width: Theme.lineBold
                                    height: Theme.icon
                                    radius: width / 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: it.e.color ?? Theme.textMuted
                                }
                                Label {
                                    anchors { left: mark.right; leftMargin: Theme.space2; right: note.left; rightMargin: Theme.space2; verticalCenter: parent.verticalCenter }
                                    text: it.e.title
                                    color: it.e.past ? Theme.textFaint : Theme.text
                                    elide: Text.ElideRight
                                }
                                Row {
                                    id: note
                                    anchors { right: parent.right; rightMargin: Theme.space2; verticalCenter: parent.verticalCenter }
                                    spacing: Theme.space1
                                    Icon { visible: !!it.e.readOnly; name: "lock"; size: 12; color: Theme.textFaint; anchors.verticalCenter: parent.verticalCenter }
                                    Label { text: it.e.note ?? ""; textStyle: "caption"; color: Theme.textFaint; anchors.verticalCenter: parent.verticalCenter }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
