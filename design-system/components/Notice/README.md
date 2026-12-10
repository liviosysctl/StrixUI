# Notice

The state of a view in one line: a service that cannot be reached, an error, a change that is paused, something done.

- Markup: `<div class="k-notice" data-kind="offline">` with the symbol, the word in `b`, a sentence after it and, where something can be done, one button at the end.
- Kinds: `offline` (warning, `wifi-off`), `error` (error, `circle-alert`), `info` (info, `info`), `done` (success, `circle-check`). The word comes first and is always there; the colour only helps.
- It sits at the top of the content it is about, never as a box around anything. Offline says from when the shown state is ("Showing the state from 11:32").
- Not for: a view with nothing in it (EmptyState), a message from the system to the person (Notification).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Notice`.

```qml
Notice { kind: "offline"; text: "Forgejo cannot be reached. Showing the state from 11:32."; action: "Retry"; onTriggered: reconnect() }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
