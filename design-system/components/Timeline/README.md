# Timeline

What happened to one thing, oldest first: the history of a ticket, an incident, a deploy.

- Markup: `<ol class="k-timeline">` with one `li.k-tl` per entry: a mark (`i`) and a `div` with a `header` (who, what, `time` at the end) and, for a comment, a `blockquote`.
- Three kinds (`data-kind`): `comment` carries the person's Avatar as its mark and its words in the quote; `event` (a label added, a mirror run) is one small line with a symbol; `state` (opened, solved, closed) has a ringed mark and reads in full text colour.
- A hair line joins the marks. Set `--timeline-ground` when the timeline stands on anything but `surface`.
- Who did it is always named, a person or a bot: a fix by an agent and one by you must never look the same.
- Not for: lines from a program (LogStream), what is still to come (Agenda).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Timeline`.

```qml
Timeline {
    model: [{ kind: "state", iconName: "circle-alert", who: "n8n", text: "opened this", time: "04:12" },
            { kind: "comment", who: "GLaDOS", bot: true, text: "found the same fingerprint in #12", time: "04:13", body: "The upload stopped after 3 of 9 volumes." }]
}
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
