# BootSplash

The boot splash (Plymouth): the owl and under it the wordmark on plain `background`.

- Start: the owl begins all in points, and the line between whole and points shows how far the start is. No percentage and no bar beside it. The two pictures `strix-owl-whole.svg` and `strix-owl-points.svg` are cropped against each other at the line.
- Shut down: the owl closes its lids.
- Disk passphrase: the owl stands still and the line field comes up under the word; typed characters show as dots.
- Wrong passphrase: the field shakes once and the text under it reads "Wrong passphrase. Try again." in `error`.
- Colours used: `background`, `text`, `text-muted`, `line`, `accent`, `error`. Nothing else, so the splash can be built per variant from six values.
- Switch the states with the control under the preview.

## In Quickshell

Not Quickshell: Plymouth, rendered by the theme engine from the theme; see surfaces.md.
