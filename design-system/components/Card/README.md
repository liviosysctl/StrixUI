# Card

A bordered box for one self-contained thing: an app in the store, a state with its own action.

- Parts: a large title, a short muted text, optional action.
- `data-interactive` makes the whole card a target: the border brightens on hover; it stays where it is.
- Cards do not nest, and a list of plain facts is not a card: use List or InfoBlock.
- Not for: records to compare (Table), the facts of one thing (Properties), entries of a history (Timeline).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Card`.

```qml
Card { title: "Zen"; text: "Web browser"; interactive: true; onClicked: ... }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
