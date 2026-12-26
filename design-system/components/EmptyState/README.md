# EmptyState

A view with nothing in it yet: no tickets, no logs for this filter, a new list.

- Markup: `<div class="k-emptystate">` with a `.k-rule`, an `h3` with one calm sentence in the large face, a `p` with what to do, and at most one button.
- The sentence says what is so ("Nothing is broken."), not what is missing in technical words ("0 results"). The `p` says what the person can do next.
- It stands where the content would be, centred in its space; nothing else in the view moves for it.
- For a short list inside a panel, the plain `k-empty` line of List is enough.
- Not for: a service that cannot be reached or an error (Notice).

## In Quickshell (Linux shell and apps)

`import Strix`, then `EmptyState`.

```qml
EmptyState { title: "Nothing is broken."; text: "New tickets from Gatus and from you land here."; action: "New ticket" }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
