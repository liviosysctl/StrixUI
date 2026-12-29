# Strix for Quickshell

The design system as a QML module, for the shell and every Linux app of Strix. Generated with the rest of `design-system/`: `Theme.qml` and `Icons.qml` come from `tokens.json`, the components from `src/qml/` in the repository.

```qml
import Strix          // Theme, Icons and the components
import Strix.Shell    // ThemeFile and Backend; these need Quickshell

ShellRoot {
    ThemeFile {}      // follows /run/strix/theme/tokens.json
    PanelWindow {
        color: "transparent"
        Button { text: "Install"; variant: "primary" }
    }
}
```

Add this folder to the import path: `QML_IMPORT_PATH=/path/to/design-system/qml`, or a link from the shell's config folder. Needs Qt 6.10 or newer.

| Module | What |
|---|---|
| `Strix` | `Theme` (every token, the albums and their plates with `show(album, plate)`, `apply()` for the engine's tokens.json; the colours turn over softly), `Icons`, and the components: Label, Icon, Surface, FocusRing, the light of the sky (`Theme.sky`): Lit, Phase, Ruler, Thumb, Letters, Button, IconButton, TextField, SearchField, Switch, CheckBox, RadioButton, Segmented, Slider, ProgressBar, Ring, Badge, Dot, ToolTip, KeyCaps, ListRow, Card, Menu, MenuItem, MenuSeparator, Dialog, SettingRow, SettingGroup (rows on a card with a title), InfoBlock, Notification, Osd, MediaPlayer, Visualizer, Calendar, Rule, Plate, Wordmark, StrixMark (the owl: its line is a progress, its lids a mood, and it turns into a sign for every part of the system) and WaitOwl, StrixButler (the butler, drawn like the owl: his mood, how loud he speaks, and the change into the owl and back), WindowFrame, Wallpaper, Workspaces, Meter, EdgeDock, SlantCard, SearchHit, HotkeyRow; the desktop: Lens (the status line and the voice on the plate), Widget and WidgetGrid (widgets on whole cells, each laid out for its shape: small, wide, tall or large; moved by a drag and sized by pulling an edge or a corner at any time, put on and taken off while `arranging`), and what widgets draw with: Trace (a figure over the last minutes as an engraved line), Hatch (how full something is, as strokes), Charge (a battery in lines), Dial (a kitchen timer that is turned to set), Signal (the waves of a wireless signal), Cover (the picture of what plays), Panel and PanelSection (the panel under a plate of the top bar), PageHead (the head of a page that fills a window: its state, large), Frost (frosted glass where the compositor blurs nothing: the plate under a plate, blurred), AlbumPicker with PlateThumb (the theme picker); and the parts every motion is made of (motion.md): Stage (where the pointer is on a window, and the waves of its presses; a Surface with `stage: true` is one), Lift (answers the pointer in place on the one spring), Echo (answers a wave), Engrave (cuts a thing in like an engraving; `Surface.engrave(x, y)`), Turn (turns a thing over like a card), Ticker (rolls a figure), Entrance (lets a thing arrive) |
| `Strix.Shell` | `ThemeFile` (watches the engine's tokens.json), `Backend` (the socket to a Rust back end, one JSON object per line) |

Each component's README in `components/` has its QML example. `gallery.qml` shows them all:

```sh
qml -I design-system/qml design-system/qml/gallery.qml
cargo strixui render-qml             # PNG per theme into build/renders/, fails on any QML error
```

## Widgets as data

`WidgetGrid` keeps no file. The shell hands it the layout and writes down what `changed(layout)` reports, so the layout can be edited by hand or by the assistant:

```json
[
  { "id": "todos", "type": "todos", "col": 0, "row": 0, "w": 4, "h": 2 },
  { "id": "uptime", "type": "uptime", "source": "~/.config/strix/widgets/Uptime.qml", "col": 9, "row": 0, "w": 4, "h": 2, "props": { "host": "git-01" } }
]
```

`col`, `row`, `w` and `h` count cells of `grid-cell` with a gap of `space-2`. A type says how small and how large its widgets may be pulled (`minW`, `minH`, `maxW`, `maxH`), and a Widget reads the cells it covers as `cols` and `rows`, and from them its `shape`, also while it is pulled. `type` names an entry of `types`; an entry with a `source` of its own loads that QML file, whose root is a `Widget`, and `props` are set on it. That is how a widget made outside the shell comes onto the desktop.
