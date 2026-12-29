# StrixUI

The design system of Strix: tokens, components, screens and motion for every surface of the system, built for Quickshell (QML) with Rust behind it: the shell and every app of Strix. An HTML bundle of the same components draws the previews.

Strix shows a plate of an album: a picture, and the two colours it is shown in. An album is a theme: a set of plates in one accent and one second colour, and a plate may have its own two, as a sunset is not a moonlit river. Nocturne, twelve prints of dusk and weather, is the default; Alpenglow shows the Alps in the last and the first light, Tides the sea from a calm to a storm, Firmament auroras, comets and eclipses. The theme picker leafs through albums and plates, and the desktop moves on to another plate of its album every 10 minutes unless the plate is kept.

![The albums](docs/renders/Albums.jpg)

![Lock screen](docs/renders/LockScreen.jpg)

## What is here

| Path | What |
|---|---|
| `design-system/` | The built system. Generated; never edit it by hand. |
| `design-system/README.md` | The brand book: principles, content, colour, type, ornament, space, imagery, symbols, layout of the shell, using the system in code |
| `design-system/motion.md` | Motion tokens, rules, the catalogue of every moving element, and the Hyprland animation block |
| `design-system/surfaces.md` | Which surface uses which stack and takes what; how Quickshell front ends talk to Rust back ends; the HTML of the previews |
| `design-system/albums.json` | The albums and their plates as data: id, title, who and when, accent and second, file and where the lens sits. The theme engine turns the plates from it |
| `design-system/tokens.json`, `tokens.css` | Every token: colours (with the terminal colours) of every album and what its plates have of their own, type, spacing, radius, shadow, line, size, duration, easing, opacity |
| `design-system/qml/` | QML module `Strix` for Quickshell (Theme, Icons and 148 components) and `Strix.Shell` (ThemeFile, Backend), the fonts, `gallery.qml` |
| `design-system/rust/strix-design/` | Rust crate for every back end: tokens, the albums with their themes and plates, the theme cycle and lock rotation, the default hotkeys. No dependencies |
| `design-system/themes/` | One `theme.toml` per album in format 1 of the StrixOS theme engine |
| `design-system/components/` | For the previews: `bundle.css` and `bundle.js` (plain HTML with `k-` classes and a small script, `window.Kit`), and for each component and screen a `README.md` (with its QML and HTML use) and a live `preview.html` |
| `design-system/fonts/` | Barlow, Big Shoulders Display, IBM Plex Mono (all SIL Open Font License) |
| `design-system/assets/Logo/` | The owl for every album, in one colour and in three sizes, its signs (`signs/`), and the butler in three sizes, for pictures and surfaces without QML |
| `design-system/assets/Wallpapers/` | The plates of the albums (`<album>-<plate>.jpg`) and the star chart, with sources and licences |
| `design-system/assets/Skies/` | For every plate whether the sun and the moon can move in its sky, with the horizon, the drawing and the mask of what stands before the sky |
| `src/` | Sources: `bundle.css`, `bundle.js`, the QML components (`src/qml/`), the hand-written Rust (`src/rust/`), fonts, the Lucide symbols in use (ISC), the owl, its signs and the butler as drawings and as data (`src/logo/`), the wallpapers and the skies of those the sun and the moon move in |
| `src/design/`, `src/components/`, `src/docs/`, `src/templates/` | The data the build reads: the albums with their colours and plates, the palette they share, every other token, the skies, the hotkeys; each component's preview, style and script; the texts; the templates of the generated Rust and QML |
| `tools/` | `strixui`, the tools of the design system in Rust (`cargo strixui` from the repository): build, contrast check, wallpapers, skies, theme repositories, renders |
| `docs/renders/` | Renderings of the shell of StrixOS and of the previews |

## Build

```sh
cargo strixui check                         # contrast of every colour pair of every plate, dark and light, ends with FAILS 0
cargo strixui wallpapers                    # remakes the plates in src/wallpapers/ (cargo strixui wallpapers nocturne: one album)
cargo strixui sheet                         # lays all plates out on docs/renders/Albums.jpg, a row for each album
cargo strixui skies                         # remakes the drawing and the mask of every sky in src/skies/ (cargo strixui skies nocturne-venice: one plate)
cargo strixui logo drawings/                # takes the owl and its signs from a folder of drawings into src/logo/
cargo strixui build                         # writes design-system/ and build/preview/
xdg-open build/preview/index.html           # every preview in the browser
cargo strixui render                        # PNG of every preview into build/renders/ (headless Chromium)
cargo strixui render LockScreen --scale 2   # one preview at scale 2
cargo strixui render-qml                    # the QML gallery for every album into build/renders/ (nocturne:venice: one plate), fails on any QML error
(cd design-system/rust/strix-design && cargo test && cargo clippy --all-targets -- -D warnings)
(cd tools && cargo test && cargo clippy --all-targets -- -D warnings)
qmltestrunner -input tools/tests -import design-system/qml   # what StrixButler does; needs a display with OpenGL, llvmpipe will do
```

`cargo strixui` is an alias in `.cargo/config.toml` for the `strixui` binary in `tools/`; the build needs only Rust (with `rustfmt` on the path it also formats the generated Rust). `render` needs Chromium or Chrome on the path, or `CHROME` set to one. `render-qml` needs Qt's `qml` tool (Qt 6.8 or newer) on the path or in `QML`; without a display Qt draws in software and shadows and blur are missing. `wallpapers` and `pack` download the scans with `curl` from the collections they come from into `build/engravings/` the first time.

## Use it

- Linux, the shell and every app (Quickshell): put `design-system/qml` on the import path, `import Strix`, and one `ThemeFile {}` from `Strix.Shell` so the colours follow the theme engine. Each component's README has its QML example.
- HTML, the previews: load `tokens.css`, `components/bundle.css` and `components/bundle.js`, write the markup from a component's README, and call `Kit.hydrate(root)`.
- Every back end (Rust): `strix-design = { git = "https://github.com/liviosysctl/strixui" }`.
- StrixOS theme engine: copy `design-system/themes/*` into `themes/` of the strixos repository; `strix-theme check` passes on all of them.
- Themes from outside: a theme repository in layout 1 (`themes/README.md` of StrixOS describes it), made with `cargo strixui pack <repository>`.
- Hyprland, Ghostty, Plymouth, the installer: take the values from `tokens.json` or the theme engine; `surfaces.md` says what each one reads.
- The colour names match the theme engine of Strix: the ten required colours of `theme.toml` have the same names, and the `term-` colours map to its `terminal` table.

## Screens

| | |
|---|---|
| ![Desktop](docs/renders/Desktop.jpg) | ![Theme picker](docs/renders/ThemePicker.jpg) |
| ![Lock screen](docs/renders/LockScreen.jpg) | ![Search](docs/renders/Search.jpg) |
| ![Dock](docs/renders/Dock.jpg) | ![Cheat sheet](docs/renders/Cheatsheet.jpg) |
| ![Settings](docs/renders/Settings.jpg) | ![Boot splash](docs/renders/BootSplash.png) |

## Not done yet

- A test that compares the QML and HTML renderings pixel by pixel; today they are compared by eye.
- The light of the sky in HTML is drawn with gradients from one fixed side; in QML it follows the sun and the moon of the picture.
- The HTML previews still draw the old theme picker, with the plates of the default album; the row of albums, the lens, the widget grid and the panel of the top bar exist in QML only.
- In the light variant the plates stay as dark as they are; a plate can bring a light picture of its own, and none does yet.
