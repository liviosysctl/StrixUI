# Person

Who did it or who it is for: the author of a comment, the one an approval waits for, the players on a server.

- Markup: `<span class="k-person">` with a `.k-avatar` (the initial) and the name; a `small` after it for a role or a time.
- A program (a bot, an agent, an automation) gets `data-bot` and a square with the `bot` symbol: a person and a program never look alike.
- Several people: `.k-people`, the avatars overlap and a `small` says how many or who. Set `--people-ground` on anything but `surface`.
- Never a photo: no pictures of people anywhere in the system.
- Not for: a category (Tag), a state (Badge).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Person`, `People`.

```qml
Person { name: "Livio"; note: "owner" }
Person { name: "GLaDOS"; bot: true }
People { model: [{ name: "Livio" }, { name: "Alex" }]; note: "2 playing" }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
