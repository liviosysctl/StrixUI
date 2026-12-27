# StrixMark

The owl of Strix, and what it turns into. Whole on its left, points on its right; the line between the two is a progress, the lids are a mood, and with a `sign` it becomes the thing a part of the system is about.

- `progress` 0 to 1 is the line. 0.5 is the owl, or the sign, as it stands. `waiting: true` lets the line run through while nobody knows how long it takes, `once: true` lets the owl wake up one time and then says `done()`.
- `sign`: start, login, locked, terminal, homelab, git, backup, update, settings, search, files, albums, network, music, notifications, passwords, power. "" is the owl. Another one and its parts move there, then it does its gesture once; `act()` plays it again, `quiet: true` leaves it out. `way` is "bend", "points" or "blink". With `arrive: true` it comes out of `from` when it is first seen.
- `open` and `wide` are the lids of the owl. They stand where they are told; put a Behavior on them to move them. `bad: true` turns the beak red.
- Any size, and the drawing follows it. The owl may lie in a flat place, 1.72 wide to 1 high, a sign needs a square (only start, login and passwords lie where the owl does). It draws only while something changes; under reduced motion a new sign is there at once.
- In HTML there are only the still pictures of `assets/Logo`.
- Not for: a symbol on a button or in a row (Icon), a task with a figure beside it (Progress, Ring).

## In Quickshell (Linux shell and apps)

`import Strix`, then `StrixMark`, `WaitOwl`.

```qml
StrixMark { width: 44 }
StrixMark { width: 64; height: 64; sign: "update"; progress: update.part }
StrixMark { width: 200; waiting: !app.ready }
WaitOwl { once: true; onDone: window.enter() }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
