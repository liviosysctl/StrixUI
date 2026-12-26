# StrixUI

The design system of Strix: tokens, components, screens and motion for every surface of the system, built for Quickshell (QML) with Rust behind it: the shell and every app of Strix. An HTML bundle of the same components draws the previews.

Strix shows a plate of an album: a wallpaper and the colour theme it is shown in. Nocturne, twelve prints of dusk and weather, is the default; the eight Roman gods (Saturnus, Janus, Apollo, Mars, Vulcanus, Neptunus, Pluto and Bacchus) are one album, each in his colours. The theme picker leafs through albums and plates, and the desktop moves on to another plate of its album every 10 minutes unless the plate is kept.

![The eight gods](docs/renders/Themes-plates.jpg)

![Lock screen](docs/renders/LockScreen.png)

The same system is published as a Claude Design System artifact, where every component can be clicked and tried, and every preview follows the theme chosen there: [Strix design system](https://claude.ai/artifact/1hVsjYsQa8J26ydqaEeWZn). Both are built from this repository.

## What is here

| Path | What |
|---|---|
| `design-system/` | The built system. Generated; never edit it by hand. |
| `design-system/README.md` | The brand book: principles, content, colour, type, ornament, space, imagery, symbols, layout of the shell, using the system in code |
| `design-system/motion.md` | Motion tokens, rules, the catalogue of every moving element, and the Hyprland animation block |
| `design-system/surfaces.md` | Which surface uses which stack and takes what; how Quickshell front ends talk to Rust back ends; the HTML of the previews |
| `design-system/albums.json` | The albums and their plates as data: id, title, who and when, theme, file and where the lens sits. The theme engine turns the plates from it |
| `design-system/tokens.json`, `tokens.css` | Every token: colours (with the terminal colours) in eight themes, one per god, type, spacing, radius, shadow, line, size, duration, easing, opacity |
| `design-system/qml/` | QML module `Strix` for Quickshell (Theme, Icons and 90 components) and `Strix.Shell` (ThemeFile, Backend), the fonts, `gallery.qml` |
| `design-system/rust/strix-design/` | Rust crate for every back end: tokens, the eight themes, the theme cycle and lock rotation, the default hotkeys. No dependencies |
| `design-system/themes/` | One `theme.toml` per god in format 1 of the StrixOS theme engine |
| `design-system/components/` | For the previews and the artifact: `bundle.css` and `bundle.js` (plain HTML with `k-` classes and a small script, `window.Kit`), and for each component and screen a `README.md` (with its QML and HTML use) and a live `preview.html` |
| `design-system/fonts/` | Barlow, Big Shoulders Display, IBM Plex Mono (all SIL Open Font License) |
| `design-system/assets/Wallpapers/` | The eight god plates, each dark and light (`<god>.jpg`, `<god>-light.jpg`), and the star chart, with sources and licences |
| `design-system/assets/Skies/` | For every plate whether the sun and the moon can move in its sky, with the horizon, the drawing and the mask of what stands before the sky |
| `src/` | Sources: `bundle.css`, `bundle.js`, the QML components (`src/qml/`), the hand-written Rust (`src/rust/`), fonts, the Lucide symbols in use (ISC), the wallpapers and the skies of those the sun and the moon move in |
| `src/design/`, `src/components/`, `src/docs/`, `src/templates/` | The data the build reads: gods and their accents, the palette, every other token, the plates, the hotkeys; each component's preview, style and script; the texts; the templates of the generated Rust and QML |
| `tools/` | `strixui`, the tools of the design system in Rust (`cargo strixui` from the repository): build, contrast check, wallpapers, skies, theme repositories, renders; and `artifact.json` |
| `docs/renders/` | Renderings of the shell of StrixOS and of the previews |

## Build

```sh
cargo strixui check                         # contrast of every colour pair and of every god theme, ends with FAILS 0
cargo strixui wallpapers                    # remakes the dark and light plates in src/wallpapers/ (cargo strixui wallpapers mars: one god)
cargo strixui skies                         # remakes the drawing and the mask of every sky in src/skies/ (cargo strixui skies nocturne-venice: one plate)
cargo strixui build                         # writes design-system/ and build/preview/
xdg-open build/preview/index.html           # every preview in the browser
cargo strixui render                        # PNG of every preview into build/renders/ (headless Chromium)
cargo strixui render LockScreen --scale 2   # one preview at scale 2
cargo strixui render-qml                    # the QML gallery for every theme into build/renders/, fails on any QML error
(cd design-system/rust/strix-design && cargo test && cargo clippy --all-targets -- -D warnings)
(cd tools && cargo test && cargo clippy --all-targets -- -D warnings)
```

`cargo strixui` is an alias in `.cargo/config.toml` for the `strixui` binary in `tools/`; the build needs only Rust (with `rustfmt` on the path it also formats the generated Rust). `render` needs Chromium or Chrome on the path, or `CHROME` set to one. `render-qml` needs Qt's `qml` tool (Qt 6.8 or newer) on the path or in `QML`; without a display Qt draws in software and shadows and blur are missing. `wallpapers` and `pack` download the engravings with `curl` from the Art Institute of Chicago and the Rijksmuseum into `build/engravings/` the first time.

## Publish to the artifact

```sh
cargo strixui build --artifact build/artifact   # build/artifact/project/... in the layout the artifact expects
```

Then publish `build/artifact/project/` to the artifact listed in `tools/artifact.json`. The wallpapers are uploads there; their ids are in `tools/artifact.json`. A new or changed wallpaper is uploaded first and its id and size are written into that file.

## Use it

- Linux, the shell and every app (Quickshell): put `design-system/qml` on the import path, `import Strix`, and one `ThemeFile {}` from `Strix.Shell` so the colours follow the theme engine. Each component's README has its QML example.
- HTML, the previews: load `tokens.css`, `components/bundle.css` and `components/bundle.js`, write the markup from a component's README, and call `Kit.hydrate(root)`.
- Every back end (Rust): `strix-design = { git = "https://github.com/liviosysctl/strixui" }`.
- StrixOS theme engine: copy `design-system/themes/*` into `themes/` of the strixos repository; `strix-theme check` passes on all eight.
- Themes from outside: a theme repository in layout 1 (`themes/README.md` of StrixOS describes it), made with `cargo strixui pack <repository>`.
- Hyprland, Ghostty, Plymouth, the installer: take the values from `tokens.json` or the theme engine; `surfaces.md` says what each one reads.
- The colour names match the theme engine of Strix: the ten required colours of `theme.toml` have the same names, and the `term-` colours map to its `terminal` table.

## Screens

| | |
|---|---|
| ![Desktop](docs/renders/Desktop.png) | ![Theme picker](docs/renders/ThemePicker.png) |
| ![Lock screen](docs/renders/LockScreen.png) | ![Search](docs/renders/Search.png) |
| ![Dock](docs/renders/Dock.png) | ![Cheat sheet](docs/renders/Cheatsheet.png) |
| ![Settings](docs/renders/Settings.png) | ![Boot splash](docs/renders/BootSplash.png) |

## Not done yet

- A test that compares the QML and HTML renderings pixel by pixel; today they are compared by eye.
- The light of the sky in HTML is drawn with gradients from one fixed side; in QML it follows the sun and the moon of the picture.
- The HTML previews still draw the gods as the themes and the old theme picker; the albums, the lens, the widget grid and the panel of the top bar exist in QML only.
- The light plates of Nocturne: in the light variant its plates stay dark.
