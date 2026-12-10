# Metric

One number that matters, with its line over the last hour: the load of a host, the memory of an instance, the players on a server.

- Markup: `<div class="k-metric" data-values="…" data-limit="…">` with the label in `span`, the value in `b` (its unit in `small`), an empty `svg` for the line, and an `em` with what changed.
- `data-values` holds the readings, oldest first; `data-limit` draws a dashed threshold. Kit draws the line, which draws itself in when the metric appears.
- The value is mono; the line stays in `text-muted`. Over the threshold, give it `data-state="warning"`: line and note turn to `warning`, and the note says it in words.
- Not for: progress of a task with an end (Progress, Ring), the load in the top bar (Meter).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Metric`.

```qml
Metric {
    label: "Memory, ai-01"; value: "13.1"; unit: "GiB"
    values: [9.8, 10.2, 11.0, 12.4, 13.1]; limit: 12
    warning: true; note: "Over 12 GiB for 9 minutes"
}
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
