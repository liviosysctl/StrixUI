# Wallpapers

The plates of the albums, each `<album>-<plate>.jpg`, 2560 by 1440, made by `cargo strixui wallpapers` from the scan at its full resolution. Every picture is in the public domain or CC0, and the collection it comes from says so.

{{PLATES}}
- `star-chart.svg`: the plain fallback without a picture, cream lines and a disc. Own drawing. Colours are fixed in the file; `Kit.wallpaper()` gives the version that follows the tokens.

Treatment of a plate: cut to 16:9 so the picture fills the screen and its edge never shows, greyed a little and darkened to one depth, so glass and text read alike on all of them. A tonal print (lithotint, aquatint, mezzotint) carries the grain of its paper and stone, which reads as noise on a screen: `smooth` in albums.json takes it out with an edge-keeping filter and keeps the forms. An etching of lines has no `smooth`, as its lines are the picture. A plate may bring a second picture for the light variant (`light`), `<album>-<plate>-light.jpg`; without one it keeps its own.

A new plate or album is an entry in `src/design/albums.json`: `accent` and `second` for the album, and for a plate where it differs, as `#rrggbb` or as OKLCH `[lightness, chroma, hue]`; title, who made it and when, credit with collection, number and licence, the source of the scan and how it is cut. Then `cargo strixui wallpapers <album>`, `cargo strixui build` and `cargo strixui check`. Whether the sun and the moon move in it stands in `src/design/skies.json` (docs/skies.md).
