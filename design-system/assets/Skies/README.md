# Skies

What the shell needs to let the sun and the moon move through the sky of a plate. `index.json` has one entry for every plate in `../Wallpapers/`, under the name of its file without the extension. A plate with a sky has a folder of that name with two pictures:

- `ink.jpg`, 2560 by 1440, grey: the drawing alone, 0 the ink and 255 the bare paper. The shader lets the light of the hour fall on it.
- `mask.png`, 1280 by 720, grey: 255 where something stands before the sky (trees, masts, roofs, hills, the ground) and hides the disc, 0 where the sky is open, soft in between.

| Key | What it says |
|---|---|
| `sky` | `false`: the plate shows no disc and keeps its own colours, only the interface takes the light. The other keys are missing then |
| `horizon` | Where a sun at 0 degrees stands, as a share of the height from the top |
| `rise` | How far above the horizon the highest sun (68 degrees) stands, as a share of the height |
| `shore` | Where water begins that gives back the sky, as a share of the height; `null` without water |
| `sun`, `moon` | The radius of the disc, as a share of the height |

A sun or moon at `alt` degrees stands at `horizon - rise * (alt / 68) ^ 0.78` above the horizon, and at `horizon - alt * 0.012` below it.
