# Tag

A category someone gave a thing: the labels of a ticket, the topics of a page.

- Markup: `<span class="k-tag">incident</span>`, or a `button.k-tag` where pressing it filters by the tag.
- A well with a `#` in front, never an outline: it must not read as a state (Badge) or as a link (Reference).
- Lowercase words as they were given; no colours per tag.
- Not for: a state or a count beside a name (Badge), a link to another thing (Reference), a person (Person).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Tag`.

```qml
Tag { text: "incident"; interactive: true; onClicked: filterBy("incident") }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
