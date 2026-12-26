// One month, Monday first, today marked in the accent. Lives in the Today panel.
import QtQuick

Column {
    id: root

    /// Any day of the month shown.
    property date month: new Date()
    property date today: new Date()
    signal picked(date day)

    MonthDays { id: count; month: root.month }

    width: 7 * Theme.control
    spacing: Theme.space1

    Item {
        width: parent.width
        height: Theme.control
        Label { text: count.title; textStyle: "aside"; anchors.verticalCenter: parent.verticalCenter }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            IconButton { iconName: "chevron-left"; onClicked: root.month = count.turned(-1) }
            IconButton { iconName: "chevron-right"; onClicked: root.month = count.turned(1) }
        }
    }

    Grid {
        columns: 7
        Repeater {
            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
            Label { width: Theme.control; height: Theme.space5; text: modelData; textStyle: "micro"; color: Theme.textFaint; horizontalAlignment: Text.AlignHCenter }
        }
        Repeater {
            model: count.days
            Rectangle {
                id: cell
                readonly property bool out: modelData.getMonth() !== root.month.getMonth()
                readonly property bool isToday: modelData.toDateString() === root.today.toDateString()
                width: Theme.control
                height: Theme.control
                radius: height / 2
                color: isToday ? LightFall.glow : tap.hovered ? Theme.surfaceRaised : "transparent"
                opacity: out ? 0.6 : 1
                HoverHandler { id: tap }
                TapHandler { onTapped: root.picked(modelData) }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                Label {
                    anchors.centerIn: parent
                    text: modelData.getDate()
                    textStyle: "caption"
                    font.weight: cell.isToday ? Font.DemiBold : Font.Normal
                    color: cell.isToday ? Theme.inkOnLight : cell.out ? Theme.textFaint : tap.hovered ? Theme.text : Theme.textMuted
                }
            }
        }
    }
}
