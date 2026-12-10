# Reference

A link to another thing, often in another service: a ticket, a page, a host, an event.

- In text: `<a class="k-ref">` with the symbol of its kind and the name, in `accent-text`. It turns to the text colour under the pointer.
- Under a thing, as rows: `<ul class="k-refs">` of `a` with the kind's symbol, the name, a `small` that says the kind and where it lives, and an `arrow-up-right` that slides in under the pointer.
- When the service behind it cannot be reached, the row keeps its place with `data-stale` and its note says "last state".
- Symbols of the kinds: `ticket`, `file-text` (page), `server` (host or instance), `calendar` (event or to-do), `gamepad-2` (game server), `scroll-text` (log).
- Not for: a row to pick from (List), a category (Tag).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Reference`, `References`.

```qml
Reference { iconName: "ticket"; text: "#142"; onClicked: open(142) }
References { model: [{ iconName: "server", text: "git-01", note: "Instance in Incus" }]; onActivated: (ref) => open(ref) }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
