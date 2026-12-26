# Skies

What the shell needs to let the sun and the moon move through the sky of a plate. `index.json` has one entry for every plate in `../Wallpapers/`, under the name of its file without the extension. A plate with a sky has a folder of that name with two pictures:

- `ink.jpg`, 2560 by 1440: the drawing alone, 0 the ink and 255 the bare paper. Grey for a print, in the colours of the picture for a painting. The shader takes its brightness as the ink and lets its colour tint the light of the hour that falls on it.
- `mask.png`, 1280 by 720, grey: 255 where something stands before the sky (trees, masts, roofs, hills, dark clouds, the ground) and hides the disc, 0 where the sky is open, soft in between.

| Key | Missing | What it says |
|---|---|---|
| `sky` | | `false`: the plate shows no disc and keeps its own colours, only the interface takes the light. It has no other keys then |
| `horizon` | | Where a sun at 0 degrees stands, as a share of the height from the top |
| `rise` | 0.5 | How far above the horizon the highest sun (68 degrees) stands, as a share of the height |
| `left`, `right` | 0.2, 1 | How far to the sides the discs go, as shares of the width |
| `disc` | 1 | The size of the discs, 1 for a sun of 0.075 and a moon of 0.082 of the height |
| `shore` | no water | Where water begins that gives back the sky, as a share of the height |
| `mist` | 0.02 | Over how much of the height the shore passes into the water |
| `gaps` | 0 | How much of the disc shows through the light parts of what stands before it. 1 for a mask that covers a tree as one patch; the others hold their gaps themselves |

A sun or moon at `alt` degrees stands at `horizon - rise * (alt / 68) ^ 0.78` above the horizon, and at `horizon - alt * 0.012` below it. Its azimuth gives an `x` from 0 to 1 with the noon in the middle; the left half goes from `left` to 0.5, the right half from 0.5 to `right`.

## Plates without a sky

*The Lonely Tower* and *Summer Evening* have a moon of their own, and *Lake of Thun* is lit by a flash of lightning: a second light would be wrong there. Of *Alpenglow*, the *Matterhorn* has the first sun on its summit, *Flüelen* and *The Lake of Zug* a sun of their own in the haze, and four more have clouds all over or too small a piece of sky. Such a plate says in albums.json where its own light is, `glow` as shares of the width and the height: the edges of the interface are lit from there (`Theme.lightAt`).

In Tides, *The North Cape by Moonlight* and *Keelmen by Moonlight* have their own moon, *The Stranded Ship* and *Flying Dutchman* their own sun, and *The Whirlpools of Naruto* shows no sky at all.

No plate of *Firmament* has a sky: aurora, comet, eclipse and moon are the light of the picture.

## A new one

1. Write an entry for the plate into `src/design/skies.json`: the values above, and the recipe of its two pictures.
   - `ink`: `[black, white, gamma]`, the greys of the scan that become 0 and 1. The paper of all plates comes out at about 0.65 to 0.75, so that they are equally light.
   - `colour`: how much of the colour of the plate the ink keeps, 0 to 1. Missing it is grey, as for all prints.
   - `calm`: takes away the grain of the paper, for a scan with much of it (0.0004 a little, 0.002 much). It also keeps the file small.
   - `margin`: `[left, right]`, so many pixels at the sides where the edge of the sheet shows; they are cut away.
   - `mask`: steps that build on each other. `solid` is an outline that stands before the sky, `dark` and `line` find dark parts and thin lines `in` an outline, `open` is an outline of sky, `snap` moves the edges to those of the drawing. `tools/src/skies.rs` describes them. All points are pixels of the plate.
2. `cargo strixui skies nocturne-venice` makes the pictures in `src/skies/`, `cargo strixui build` brings them here.
3. Look at the plate in the light of the shell: at sunrise, noon and sunset, at night with a full and a thin moon, and at full size where the disc meets an edge. If a halo, a hard edge or a shifted colour stays, the plate gets `"sky": false`.

*Sunset* has no recipe: its pictures were made by hand, and `cargo strixui skies` leaves them alone.
