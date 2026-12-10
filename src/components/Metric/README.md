One number that matters, with its line over the last hour: the load of a host, the memory of an instance, the players on a server.

- Markup: `<div class="k-metric" data-values="…" data-limit="…">` with the label in `span`, the value in `b` (its unit in `small`), an empty `svg` for the line, and an `em` with what changed.
- `data-values` holds the readings, oldest first; `data-limit` draws a dashed threshold. Kit draws the line, which draws itself in when the metric appears.
- The value is mono; the line stays in `text-muted`. Over the threshold, give it `data-state="warning"`: line and note turn to `warning`, and the note says it in words.
- Not for: progress of a task with an end (Progress, Ring), the load in the top bar (Meter).
