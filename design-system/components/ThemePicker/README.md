# ThemePicker

The theme picker (Super G) over the dimmed desktop. A theme is an album: a set of plates in one accent and one second colour, and a plate may have its own two. Choosing a plate sets the wallpaper and the colours at once. This preview leafs through the plates of the default album; the picker of the shell (`AlbumPicker`) shows the albums as the row of cards and the plates of the chosen one in a tray under it.

- The middle card names the plate in `emblem`, with a dot in its accent and who made it under it.
- A plate changes only what follows its two colours: the accent and its family (`accent-hover`, `accent-pressed`, `accent-soft`, `accent-text`, `on-accent`, `focus`, `border-active`), `second` with `second-soft` and `second-text`, the keywords, types, strings and numbers of code, the series of a chart, the cursor and the selection of the terminal, and the tint of `light`. The grounds follow the album. Text, `line`, `alert` and the status colours are the same everywhere, so readability never depends on the picture. In code: `data-theme="nocturne-venice"` on the root, or on any element to scope it.
- The plate changes by itself every 10 minutes (`theme-cycle`): another one of the album at random, never the same one, spreading from the middle of the screen with the same reveal. A plate chosen by hand starts a new cycle.
- "Keep this plate" stops the change; K turns it on and off while the picker is open. The cycle keeps counting while it is on, and a change that falls due is skipped. Turned off again, nothing happens at once: the next plate comes at the next turn of the running cycle. Under the switch the time to the next plate is shown, or, while kept, the time to the next turn.
- The lock screen keeps its own rule: another plate at every lock, whatever the desktop shows.
- Browse with the arrow keys, the wheel or a click on a neighbour; Enter or a click on the middle card spreads the plate as a growing circle from the click point over `dur-reveal`, then the colours turn and the picker fades.

## In Quickshell

A full-screen overlay `PanelWindow` (layer overlay, keyboard focus exclusive) with `Wallpaper { dim: true }` and an AlbumPicker: a row of SlantCard, a tray of PlateThumb, a Segmented for the variant and `Switch { text: "Keep this theme" }` with KeyCaps K. The cycle (every 10 minutes, Keep) runs in the Rust theme service (`strix_design::Cycle`); the picker sends the choice and the keep flag over its Backend socket.
