What comes, day by day: appointments, the timetable, planned work.

- Markup: `<div class="k-agenda">` with one `section` per day: an `h4` with the date (serif italic, a `small` note after it), then `.k-event` rows.
- A row: start time in mono, the mark of its calendar (`--cal`), the title, and a `small` note at the end (the calendar's name, a lock for read only).
- Calendars take their colours from `chart-2` to `chart-5`; the name stays next to the mark, so the colour never has to say it alone. `chart-1`, the accent, is kept for now.
- Now is one line in the accent with the time (`.k-now`), between the event before and the one after. Past rows fade to `text-faint` (`data-past`); all-day rows show "All day" in place of a time (`data-allday`).
- A row that opens something is an `a` or `button`.
- Not for: picking a date (Calendar), history that already happened (Timeline).
