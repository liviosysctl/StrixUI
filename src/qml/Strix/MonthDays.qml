// Counts a month the way a calendar shows it: six weeks from a Monday on, with the days of the months
// beside it. It draws nothing; Calendar and DateRange stand on it.
//   MonthDays { id: count; month: root.month }    Repeater { model: count.days }
import QtQuick

QtObject {
    /// Any day of the month
    property date month: new Date()
    readonly property var names: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    /// The month as its head names it: "December 2026"
    readonly property string title: names[month.getMonth()] + " " + month.getFullYear()
    readonly property var days: {
        const y = month.getFullYear(), m = month.getMonth()
        const first = new Date(y, m, 1)
        const lead = (first.getDay() + 6) % 7
        const out = []
        for (let i = 0; i < 42; i++) out.push(new Date(y, m, 1 - lead + i))
        return out
    }
    /// The first day of the month that stands `by` months further
    function turned(by) { return new Date(month.getFullYear(), month.getMonth() + by, 1) }
}
