# Agenda

What comes, day by day: appointments, the timetable, planned work.

- Markup: `<div class="k-agenda">` with one `section` per day: an `h4` with the date (serif italic, a `small` note after it), then `.k-event` rows.
- A row: start time in mono, the mark of its calendar (`--cal`), the title, and a `small` note at the end (the calendar's name, a lock for read only).
- Calendars take their colours from `chart-2` to `chart-5`; the name stays next to the mark, so the colour never has to say it alone. `chart-1`, the accent, is kept for now.
- Now is one line in the accent with the time (`.k-now`), between the event before and the one after. Past rows fade to `text-faint` (`data-past`); all-day rows show "All day" in place of a time (`data-allday`).
- A row that opens something is an `a` or `button`.
- Not for: picking a date (Calendar), history that already happened (Timeline).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Agenda`.

```qml
Agenda {
    now: "10:40"
    days: [{ title: "Today", note: "Thursday 10 December", events: [
        { time: "08:00", title: "Pitch rehearsal", note: "School", color: Theme.chart2, past: true },
        { time: "13:30", title: "Backup check", note: "Homelab", color: Theme.chart3 }] }]
    onActivated: (event) => open(event)
}
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
