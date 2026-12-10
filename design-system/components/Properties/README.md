# Properties

The facts of one thing, label beside value: a server, a ticket, a file, a package.

- Markup: `<dl class="k-props">` with `dt` and `dd` pairs. Values that are typed (addresses, hashes, paths) get `k-mono`.
- The column pairs label and value, so the `::` of running text is left out here. Long values wrap; the labels stay in line.
- An `h4` in the list starts a group with a hair line under it.
- Not for: the system facts in About and `strix-info` (InfoBlock, with its frame), records with columns (Table).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Properties`.

```qml
Properties {
    width: 360
    model: [{ heading: "Instance" }, { label: "Role", value: "Forgejo" }, { label: "Address", value: "192.0.2.20", mono: true }]
}
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
