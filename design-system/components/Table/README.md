# Table

Records with columns: instances, packages, files, people. Made to be read across and sorted.

- Markup: `<div class="k-table-wrap">` around `<table class="k-table">` with `thead` and `tbody`. A column that takes the rest of the width and cuts long text gets `k-fill`.
- Numbers, sizes and times go in `k-num` cells: right-aligned, mono. Names that are typed (hosts, paths, versions) take `k-mono`.
- A sortable column has a `button` in its `th` with a `chevron-up` symbol; `aria-sort` marks the column in use. Kit sorts numbers as numbers and lets the rows enter again in their new order.
- Rows that open something get `tabindex="0"`: Up and Down move, Enter opens (`k-open`), a click selects (`k-select`). The chosen row is raised with a short accent line on its left.
- Hair lines between rows, never stripes. The header stays at the top when the table scrolls; set `--table-ground` when it stands on anything but `surface`.
- Not for: a list to pick one thing from (List), the facts of one thing (Properties), a stream of lines (LogStream).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Table`.

```qml
Table {
    columns: [{ title: "Instance", role: "id", mono: true, width: 120 }, { title: "Role", role: "role", fill: true },
              { title: "Memory", role: "mem", numeric: true, sort: "memGiB", width: 90 }]
    model: instances
    onActivated: (row) => open(row.id)
}
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
