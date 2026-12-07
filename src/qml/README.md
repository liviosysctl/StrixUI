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

Add this folder to the import path: `QML_IMPORT_PATH=/path/to/design-system/qml`, or a link from the shell's config folder. Needs Qt 6.8 or newer.

| Module | What |
|---|---|
| `Strix` | `Theme` (every token, the eight themes, `apply()` for the engine's tokens.json, `preview(id)`), `Icons`, and the components: Label, Icon, Surface, FocusRing, Button, IconButton, TextField, SearchField, Switch, CheckBox, RadioButton, Segmented, Slider, ProgressBar, Ring, Badge, Dot, ToolTip, KeyCaps, ListRow, Card, Menu, MenuItem, MenuSeparator, Dialog, SettingRow, InfoBlock, Notification, Osd, MediaPlayer, Visualizer, Calendar, Rule, Plate, Wordmark, WindowFrame, Wallpaper, Workspaces, Meter, EdgeDock, SlantCard, SearchHit, HotkeyRow; and the parts every motion is made of (motion.md): Stage (where the pointer is on a window, and the waves of its presses; a Surface with `stage: true` is one), Lift (answers the pointer in place on the one spring), Echo (answers a wave), Engrave (cuts a thing in like an engraving; `Surface.engrave(x, y)`), Turn (turns a thing over like a card), Ticker (rolls a figure), Entrance (lets a thing arrive) |
| `Strix.Shell` | `ThemeFile` (watches the engine's tokens.json), `Backend` (the socket to a Rust back end, one JSON object per line) |

Each component's README in `components/` has its QML example. `gallery.qml` shows them all:

```sh
qml -I design-system/qml design-system/qml/gallery.qml
cargo strixui render-qml             # PNG per theme into build/renders/, fails on any QML error
```
