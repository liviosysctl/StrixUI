# Wallpapers

The plates of the albums, each `<album>-<plate>.jpg`, 2560 by 1440, made by `cargo strixui wallpapers` from the scan at its full resolution. Every picture is in the public domain or CC0, and the collection it comes from says so.

{{PLATES}}
- `star-chart.svg`: the plain fallback without a picture, cream lines and a disc. Own drawing. Colours are fixed in the file; `Kit.wallpaper()` gives the version that follows the tokens.

Treatment of a plate: cut to 16:9 so the picture fills the screen and its edge never shows, greyed a little and darkened to one depth, so glass and text read alike on all of them. A tonal print (lithotint, aquatint, mezzotint) carries the grain of its paper and stone, which reads as noise on a screen: `smooth` in albums.json takes it out with an edge-keeping filter and keeps the forms. An etching of lines has no `smooth`, as its lines are the picture.

An album of paintings keeps its colours: it has a `tone` instead of the `grey` of its plates, one treatment for all of them, and a plate may name single values of its own. The picture is stretched between its darkest and lightest parts, `contrast` lets the darks fall away, the light is set so that the plate has `depth` on average, and nothing passes the `ceiling`: foam and suns bend towards it. `saturation` is how much of the colour stays, `deep` the colour of the deepest shadow, and `grain` a fine even grain that ties scans of unlike sharpness together.

A plate may bring a second picture for the light variant (`light`), `<album>-<plate>-light.jpg`; without one it keeps its own.

Firmament keeps its colours: `tone`, once for the album and over it per plate, bends every picture to a nearly black sky with one curve and one shadow. `depth` is how bright a plate is on average, `black` the grey of the scan that is bare ink, `ceiling` what nothing passes, `contrast` how far the darks fall away, `saturation` the colour (over 1 where the thin inks of a lithograph need it on a screen), `deep` the colour of the shadow, `grain` a fine grain that keeps a glow from showing steps. For its sheets there are three more values:

- `turn`: quarter turns to the right, for a picture that lies on its side in a book.
- `beside`, `[left, right]`: the share of the width that stays beside an upright sheet. It is filled with the bare sky of the edge of the sheet, in its own grain. Only for a sheet whose sky is plain there; nothing is drawn.
- `mend`, `[x, y, radius, from x, from y]` in pixels of the plate: lays bare sky over damage of the sheet, a rubbed spot or a hair. Never over a part of the drawing.

A plate with a light of its own says where it is with `glow`, `[x, y]` as shares of the width and the height (docs/skies.md).

A new plate or album is an entry in `src/design/albums.json`: `accent` and `second` for the album, and for a plate where it differs, as `#rrggbb` or as OKLCH `[lightness, chroma, hue]`; title, who made it and when, credit with collection, number and licence, the source of the scan and how it is cut. Then `cargo strixui wallpapers <album>`, `cargo strixui build` and `cargo strixui check`. Whether the sun and the moon move in it stands in `src/design/skies.json` (docs/skies.md).
