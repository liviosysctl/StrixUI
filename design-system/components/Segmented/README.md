# Segmented

Two to four short options, one always chosen. Also the tab switch at the top of a panel.

- Markup: `<div class="k-seg"><button aria-selected="true">Dark</button><button>Light</button></div>`. `Kit.hydrate()` adds the thumb.
- The labels never move: every label has the same weight in both states. Only the lit thumb runs to the chosen one (`Thumb` in QML: its front goes ahead, its end follows).
- As tabs: `data-for="#id"` points at a `.k-tabs` container; its sections switch with a short slide in the direction of travel.
- Listens to `change` with `detail.index` and `detail.value`. Left and right arrows move the choice.

## In Quickshell (Linux shell and apps)

`import Strix`, then `Segmented`.

```qml
Segmented { model: ["Dark", { text: "Light", enabled: false }]; currentIndex: 0; onActivated: i => ... }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
