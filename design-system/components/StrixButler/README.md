# StrixButler

The butler, for the places where he speaks: whole on his left, points on his right, like the owl. Every part of him is a part of the owl, the brim its ears, the monocle its eye, and so he can become it and come back. The symbol of Strix stays the owl (StrixMark).

- `mood`: rest, greeting, listening, thinking, talking, done, fault, asleep. Greeting, done and fault happen once, then he stands as at rest and says `over("greeting")`; `again()` does the mood once more. The others last until another one is set.
- `loudness` 0 to 1 is how loud the voice is right now, and only counts while he is talking: the light of the monocle and the rays on his right follow it. He has no mouth that moves.
- `owl: true` turns him into the owl, false brings him back, and `over("owl")` or `over("butler")` says when. There are three ways, "swing", "turn" and "trick", out of a shuffled bag: each comes once before one comes again, and never the same twice in a row. `way` sets one. He is one or the other: nothing stops half way.
- `arrive: true` lets him come out of gold dust when he is first seen, `appear()` does it again.
- At rest he stands still and draws nothing. `breathes: true` lets him breathe, blink and catch the light in his glass, for a place where he is alone and large; it draws in every frame. Where nobody sees him nothing runs, and what he had begun is over.
- Any size. The points are fine from 80 pixels, coarse from 30 to 79, and below 30 the right half is half as strong; there the lasting moods only take their pose. Dust and rays reach 18% over his edge: leave them that room, and do not clip him.
- Under reduced motion every mood and every change is there at once, without dust and rays.
- In HTML there are only the still pictures of `assets/Logo` (`strix-butler.svg`, `-mid`, `-small`).
- Not for: the symbol of Strix or of a part of it (StrixMark), a face for a person (Person), a sign that something takes time (WaitOwl, Progress).

## In Quickshell (Linux shell and apps)

`import Strix`, then `StrixButler`.

```qml
StrixButler { width: 64; mood: chat.waiting ? "thinking" : "rest" }
StrixButler { width: 200; arrive: true; mood: voice.speaks ? "talking" : "listening"; loudness: voice.level }
StrixButler { width: 44; owl: !butler.present; onOver: what => { if (what === "butler") mood = "greeting" } }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
