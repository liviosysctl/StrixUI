Strix is a NixOS-based system with its own desktop. Its default look is a dark study: near-black surfaces, old engravings of Roman gods as the ground, one accent colour that belongs to the god on the wallpaper, type from an old printing house beside a quiet monospace. It should feel like a terminal kept in a library. Everything is small, thin and exact; nothing is chunky.

This system is the single source for that look on every surface: the desktop shell (bar, dock, lock screen, greeter, theme picker, search, notifications), the Linux apps (settings, the store, the graphical installer), the terminal, the boot splash and the text installer. Every own program has its back end in Rust and its front end in Quickshell (QML); an HTML bundle of the same components draws the previews. Surfaces lists what each one takes.

## Principles

- Old and exact. The mood comes from engravings, an old-style serif and small ornaments. The work is done in a plain grotesque. Never mix the roles: nothing you operate is set in the serif, and nothing that sets the mood is set in the grotesque.
- One accent. `accent` marks the single most important thing in a view: the main action, the selected segment, the active workspace, running progress, the cursor, and the disc on the wallpaper; the focused window shows it only quietened, as `border-active`. Its colour belongs to the god of the moment (Strix red under Saturnus, the default), but there is only ever one. If two things carry it, one of them is wrong.
- Fine, not heavy. Text is 13px, everything that is pressed is 30px high, lines are one pixel, corners are 8px, and 16px on the plates that hold their content with padding. When in doubt, make it thinner and leave more room around it.
- One plate. Whatever floats stands on smoked glass: the surface colour at `glass`, a fine grain at `grain`, a little light on its upper edge, a hair line in the text colour at `glass-line`, and the compositor blurs what lies behind. Widgets, panels, dialogs, menus, windows of the shell and every button of the top bar are this plate; nothing gets a ground of another kind.
- Lines, not fills. State is shown with a line, a border or a word before it is shown with a filled box.
- A component for its job. Each component is made for one job and does only that one. When none fits, a new one comes into the system; one that looks close is never borrowed for a job it was not made for, just to keep the line. The system holds together through its tokens and its rules, not through parts bent into roles they do not fit (Patterns).
- Everything that can move, moves, and every motion uses the tokens in the Motion section.
- It answers when you move (direct manipulation): what the pointer is on answers where it stands and never moves, a press runs across the window and lights what it passes, and what opens is cut in like a copper engraving from where it was opened. Every motion is made of the same parts (motion.md), so all of them belong together, and they are those of Desktop 0 in Aperture.

## Content

- Write all interface text in English, in sentence case: "Shut down", "Lock screen", "You are up to date".
- Be plain and short. Say what happened, then what to do: "Wrong password", "Wrong passphrase. Try again.", "No network. The store needs a connection to load the app list."
- Buttons are verbs: "Install", "Check", "Erase disk". A dialog's button repeats the verb of its title, never "OK".
- Address the person as "you". The system does not say "I" or "we".
- Pair a label with its value using `::` with a space on each side: `Kernel :: 6.18.2`. The label is bold (`label`), the value regular (`value`), the `::` is `text-faint`. In a column of facts (Properties) the alignment pairs them: there the label is `text-muted` and the `::` is left out.
- Numbers carry their unit with a space, in binary units for storage: `7.4 GiB`, `162 GiB of 952 GiB`. Percent has no space: `17%`. Time is 24-hour by default: `21:04`.
- Dates read "Tuesday, 10 November"; short form "Tue 10 Nov".
- Greetings and the motto are lowercase: "good evening, livio", "nocte vigilat".
- Plate captions name the god or the work, then the engraver, the place and the date: "Pluto with his two-pronged fork and Cerberus in his niche. Jacob Binck after Rosso Fiorentino, 1530". Where a likeness is a stand-in, the caption says so.
- Never use emoji, anywhere, including sample text, notifications and terminal output.
- Never set labels in capitals with letter-spacing, never separate items with a middle dot, never draw a coloured box around a statement, never stripe table rows, and never use green, yellow and red together as a status code.
- The system's name appears only where a person reads it. Component and class names are neutral (`k-`, `Kit`), so the name can change in one place.

## Colour

- Ground: `background` for the desktop, splash and installer; `surface` for windows, panels, cards and the dock; `surface-raised` for hover and selected rows; `surface-sunken` for wells (fields, tracks).
- Text: `text` for what must be read, `text-muted` for secondary text and resting symbols, `text-faint` only for placeholders, line numbers, timestamps and the `::` separator.
- The accent as a fill is `accent`, with `on-accent` on top (white on the dark accents, near-black on the light ones). The accent as text or as a symbol is `accent-text`; `accent` itself is not meant to be read as text. Hover and press of a red fill are `accent-hover` and `accent-pressed`.
- Lines: `border` for decorative lines and inactive windows, `border-active` for the focused window (the accent quietened, never the full accent), `border-strong` for anything that carries meaning (control outlines), `line` for the cream line work of the wallpaper, bracket frames and the edge of the chosen theme card.
- Status is always a word or a symbol first. `error`, `warning`, `success` and `info` are muted and are used as text or a 1px border, never as a filled area.
- Focus is `focus-ring` on every control: a 2px gap in `background`, then 2px of `focus`. Never the browser's blue.
- Code uses the `syntax-` tokens; charts use `chart-1` to `chart-5` in order, and `chart-1` is the series that matters.
- The terminal uses the `term-` tokens. They are quieter than usual on purpose, so the cursor in the accent and a red error stay the loudest things in a window.

### The theme engine

The ten required colours of `theme.toml` have the same names here: `background`, `surface`, `border`, `text`, `text-muted`, `accent`, `on-accent`, `focus`, `error`, `warning`. Every other colour token is an extra colour under the same name. `term-background`, `term-foreground`, `term-cursor`, `term-selection` and the sixteen `term-` colours map to the keys of the `terminal` table without the prefix. All contrast rules of the engine hold: text 4.5:1 on background and surface, focus 3:1, terminal text 4.5:1.

### Themes: one per god

Strix shows a plate of an album. An album is a set of plates, and each plate names the colour theme it is shown in; the theme picker (Super G) leafs through the albums and their plates, and choosing a plate sets wallpaper and colours at once. Nocturne is the default: twelve prints of dusk and weather, all in Strix red. The eight Roman gods are one album, each plate in the colours of its god. In the tokens the god themes are the colour themes: `saturnus` is the first and the default, and `data-theme="<god>"` on the root (or on any element) switches to another. The desktop changes by itself to another plate of its album every 10 minutes (`theme-cycle`) unless the plate is kept in the theme picker.

On the plate stands the lens: a circle in which the plate is brighter, in the middle of the screen or where the plate puts it. It is the status line of the desktop and its voice: a running job draws on its edge, the assistant listens, thinks and speaks there, and only then does it take the accent. The widgets of the desktop stand on a grid of `grid-cell`; each covers whole cells, can be put on, taken off, moved and sized, and their layout is plain data that the person or the assistant writes.

| God | `accent` | `background` | Colour |
| --- | --- | --- | --- |
| Saturnus | `#c8102e` | `#080707` | Strix red. Saturn, lord of time and of the night hours; the default. |
| Janus | `#678d7e` | `#040807` | Patina, the green of old bronze doors and keys. |
| Apollo | `#b5925a` | `#090704` | Antique gold, worn brass. |
| Mars | `#9f5836` | `#0b0605` | Rust, iron and burnt sienna. |
| Vulcanus | `#85895b` | `#070804` | Olive, the patina on old bronze from the forge. |
| Neptunus | `#546d85` | `#05080b` | Deep water, slate and ink blue. |
| Pluto | `#746388` | `#08060a` | Heather, faded plum. |
| Bacchus | `#93535e` | `#0b0607` | Claret, old wine. |

- A god theme sets only `background`, `surface`, `surface-raised`, `surface-sunken`, `border`, the accent family (`accent`, `accent-hover`, `accent-pressed`, `accent-soft`, `accent-text`, `on-accent`, `focus`, `border-active`) and `term-background`, `term-cursor`, `term-selection`. Grounds keep the default's lightness and take only a faint tint of the god's hue. Everything else is shared, so text, status and syntax read the same under every god.
- The colours follow dark academia: deep, muted and warm, like leather, brass, ink and old bindings. Every accent but the default's has an OKLCH chroma between 0.05 and 0.11, so none is pure or bright; only the Strix red stays at full strength, as the colour of the brand.
- The accent of each god is chosen by hand; the rest is derived in OKLCH by `cargo strixui build`, and `cargo strixui check` checks every pair: text 4.5:1 on all grounds, `accent-text` 4.5:1 on grounds and `accent-soft`, `on-accent` 4.5:1 on all three fills, `focus` and the accent fill 3:1.
- Light accents (Janus, Apollo and Vulcanus) carry near-black text; dark ones (Saturnus, Mars, Neptunus, Pluto and Bacchus) carry white. Use `on-accent`, never a fixed white.
- `error` stays red under every god. Under Saturnus the error and the accent are both red; that is why status is always a word first.

## Type

- Three families, three jobs. `sans` (Hanken Grotesk) is the interface: data, labels, controls. `serif` (Cormorant Garamond, after the Garamond types of the 16th century) is the voice: titles, dates, italic asides, the motto, the wordmark and theme names, the large clock. `mono` (IBM Plex Mono) is what is typed: commands, paths, key names, the terminal. Numbers are lining and tabular everywhere.
- All three are licensed under the SIL Open Font License and are shipped with every surface, so every surface renders the same.
- Use the styles by name. Wordmark, serif italic: `display` (wordmark on lock screen and splash), `emblem` (theme names, the name in About). Serif: `clock`, `title-lg`, `title`, `subtitle`, `aside`, `motto`. Sans: `heading`, `body`, `label`, `value`, `caption`, `micro`. Mono: `code`.
- The wordmark styles are for one or two words that are a name. Never a sentence, never a label, never below 36px.
- The serif has one weight. Emphasis in the serif is italic; emphasis in mono is weight 600. Do not underline and do not colour text for emphasis.
- Never set the serif below 22px (the motto, a part of the logo, is the one exception), and never use it for controls, values, list rows or the second line of a row: that line is `caption`.
- The serif has old-style figures only. Set dates and anything with digits in its italic, where the figures read clearly, and keep bare numbers (the clock, values, versions) in mono.
- The wordmark is the name in `display` or as `.k-wordmark`. The symbol is the owl: a pen drawing of a horned owl standing a little sideways, cream lines on dark, no ring, its eyes the only colour, in the accent of the theme (`assets/Logo/strix-owl.svg` in Strix red, `strix-owl-<god>.svg` for every god). Use it as it is; do not draw another symbol or a monogram. Below about 64 pixels the drawing closes up: there `strix-owl-small.svg` takes its place, the same outline with the eyes, the brows, the beak and a few bars.
- The motto "nocte vigilat" sits under the wordmark in `motto`: lowercase and italic, never spaced out: lowercase is not letterspaced. It appears on the lock screen, the greeter, the splash, About and system info, nowhere else.

## Ornament

- `.k-rule` is a hair line with a small open lozenge in the middle, as between the parts of an old title page. Use it once in a view to part the mood from the matter: under the wordmark, between the date and the weather, above the update card.
- `.k-plate` names a picture in one line of `caption`, in the form "Pluto with his two-pronged fork and Cerberus in his niche. Jacob Binck after Rosso Fiorentino, 1530". The screens of the desktop do not show it: where a picture comes from belongs in the repository, not on the screen.
- InfoBlock's double-line brackets are the only frame. Use them for system facts, once per view.
- `.k-grain` lays a fine grain over a full-screen picture. Use it on wallpapers only, never on surfaces.
- That is the whole stock of ornament. No flourishes, corner pieces, drop caps or borders made of pattern.

## Space, shape and depth

- One grid of 4. Spacing steps are 4, 8, 12, 16, 24, 32, 48 and 64 (`space-1` to `space-8`), and no measure lies between them. A plate stands `space-2` from the screen edge and from the next plate; buttons that belong together stand `space-1` apart. A plate pads by `space-2` around rows and controls, by `space-3` around text, and a window by `space-5`. A row or a button pads by `space-2` beside a symbol and `space-3` beside words alone; a symbol and its word stand `space-2` apart.
- Windows sit `space-2` apart and `space-2` from the screen edge and the top bar. Keep the gaps even; the engraving should show between windows.
- Three corners. `radius-md` (8px) for every control and for windows: buttons, fields, list rows, wells, the buttons of the top bar. `radius-lg` (16px) for the plates that hold their content with padding: widgets, panels, dialogs, notifications, the cards and the tray of the theme picker. `radius-sm` (6px) for the marks that stand inside them: key caps, badges, the checkbox, the thumb of a segmented control. `radius-pill` is only for the switch, radios, count badges and progress. A plate that holds controls close to its edge (a step or a step and a half away: the search, a quick panel, the clipboard, the calendar under the clock) rounds its corners by `radius-md` plus that distance, so they run parallel to the corners inside; in QML that is `Surface { inset: Theme.space2 }`. A plate whose content stands further in takes `radius-lg`.
- Every border and track is `line-hair` (1px). Only the filled part of a progress line or ring is `line-bold` (2px).
- Shadows are soft and dark: `shadow-pop` under toolbars and tooltips, `shadow-window` under windows, `shadow-panel` under panels, dialogs and menus. A surface gets a shadow or nothing; never a glow.
- Sizes: everything that is pressed or typed into is `control` (30px) high: buttons, fields, list rows, the buttons of the top bar. The marks are `mark` (18px): key caps, badges, the switch. A symbol is `icon` (16px), everywhere. The top bar takes `bar-height` (38px): one control and its margin to the screen edge.

## Wallpaper and imagery

- Wallpapers are engravings of Roman gods in neutral ink and paper; the only colour is the god's. The sheet fills the screen and its edge never shows. Every god has two plates. Dark: almost black, with a neutral glow around one fine ring in the `accent` on the head. Light: lit from the middle and falling off to black at the edges, the paper inside the ring takes the `accent`. The ring is a lens over the one picture, never a second crop.
- The accent is rare. It marks what is selected or active, the one title of a surface (window, page, dialog), and the border of the active window (`border-active` is the `accent`). Every other line (`border`, `border-strong`) and every heading inside a surface stays neutral. Floating surfaces are smoked glass: the surface colour at the `glass` opacity, blurred by the compositor.
- The plates are in the Wallpapers asset group, album by album. Nocturne, the default, has twelve: prints by Whistler, Rembrandt, Palmer, Turner, Lalanne, David Lucas after Constable and a charcoal by Appian, from the open-access collection of the Metropolitan Museum of Art (public domain), each darkened to the same depth. The gods have eight, one per god: Saturnus, Janus, Apollo, Mars, Vulcanus, Neptunus, Pluto and Bacchus, from the Rijksmuseum (public domain). The desktop changes to another plate of its album every 10 minutes (`theme-cycle`) unless the plate is kept in the theme picker; the lock screen shows another plate at every lock, never the same twice in a row. The group's README gives title, engraver, date, source and licence for each.
- Crop to the upper body: head, shoulders, arms. Keep the top 110px and the bottom 90px of a wallpaper dark so the bar and the dock stay readable.
- Under the lock screen and the theme picker the wallpaper is dimmed to `dim-wallpaper` and softened slightly.
- Add further gods only as engravings or etchings in the public domain from a collection that says so, as a theme of their own whose accent is far enough in hue from the others (at most eight god themes), treated the same way, with source and licence written into the README. No photographs, no paintings in colour, no characters, no artwork of other projects.
- `Kit.wallpaper()` still returns the plain star chart drawn with the tokens (cream lines and the disc, no picture). It is the fallback where a picture cannot be shipped: the boot splash and the installer.

## Help and hotkeys

- The interface does not explain itself in sentences. No component carries a line such as "Enter applies, Esc closes" or "drag to move".
- The cheat sheet explains the keys, all in one place: Super K opens it over the desktop, with every hotkey in groups, a filter, and a direct way into Settings › Hotkeys, where every binding can be changed and new ones added.
- A single key chip (`.k-kbd`) may stand next to a control where one key matters and is not obvious: Esc in Search, K for "Keep this theme" in the theme picker. Never more than one or two in a view, and never with a sentence around them.
- In the design system's own previews, a note that only exists to try the preview (a demo password, a faster clock) starts with "Preview only" and sits small and faint in a corner. It is not part of the design.

## Symbols

- Symbols are Lucide (ISC licence), bundled with the system: 24px grid, drawn thin at a 1.25 stroke, round caps, in the current text colour. In QML `Icon { name: "wifi" }` (the `Icons` singleton lists the names), in HTML `<i class="k-icon" data-icon="wifi"></i>` (`Kit.icons` lists them).
- Size: `icon` (16px) everywhere; only the symbol inside a badge is smaller.
- A symbol stands alone only where its meaning is certain (power, search, close, Wi-Fi, sound). Otherwise it sits beside a word, or carries a Tooltip.
- No emoji, no coloured symbols, no symbols as decoration.

## Layout of the shell

- The top bar has no band of its own: its chips sit on the engraving, and chips that belong together share one plate of smoked glass (`ChipGroup`), parted by hair lines. Left: search, the clock (only its symbol while the clock of the desktop shows the time), CPU and memory. Middle: the workspaces. Right: the state of the machine (network, Bluetooth, sound, battery, a recording, the microphone), then the tray, staying awake, the bell with its count and power. What is playing is in the dock. A panel hangs from the plate of its button (`Panel`): flush under it, its edge the plate's, the corners between them square (`ChipGroup.hangs`, `Panel.joins`), so the plate goes on downwards.
- The dock is for doing, and it is part of the bottom edge of the screen. At rest it is a tab `dock-rest` (5px) high with a short line in the accent. When the pointer reaches the bottom edge it rises to one row of controls and its margin (38px) and widens to show settings, the date with the weather, media, Wi-Fi, Bluetooth, sound and about. Each symbol lets its panel grow out of it. It never floats above the edge.
- Search (Super Space) is the one way in to everything else: a single field over the dimmed desktop that finds apps, the actions of the system menu, settings down to a single row, and commands. With an empty field it is the system menu itself. There is no separate app launcher or system menu.
- The clock, the bell and power exist only in the bar. Network, sound and updates exist only in the dock.
- Notifications arrive top right under the bar. The OSD appears bottom centre.
- The lock screen puts everything in one narrow column on the left, the wordmark bottom right, the plate caption bottom centre. The greeter uses the same parts, centred.

## Patterns

An app is made of a handful of jobs, and each job has its component. Pick by the job, not by what looks close: a component that is near a job but not made for it is the wrong one, however well it matches the rest of the view.

| The job | The component | Not |
| --- | --- | --- |
| Records with columns, to compare, sort and open | Table | List, Card |
| The facts of one thing | Properties | InfoBlock, which is only the about box of the system |
| What comes, day by day | Agenda | Calendar, which is for picking a date |
| What happened to one thing | Timeline | LogStream, a stack of Cards |
| Lines from programs as they come | LogStream | List, Terminal |
| One number over time, with its threshold | Metric | Progress, Ring, Meter |
| A task that has an end | Progress, Ring | Metric |
| A short state or a count beside a name | Badge | Tag, Reference |
| A category someone gave a thing | Tag | Badge |
| A link to another thing, often in another service | Reference | Badge, Button |
| Who did it, a person or a program | Person | Badge, a photo |
| Something that waits for a yes | Approval | Dialog, Notification |
| The state of a view: offline, an error, done | Notice | Notification, a coloured box |
| A view with nothing in it yet | EmptyState | Notice |
| Where the data comes from and how fresh it is | Source | Badge |

- The README of every component that can be mistaken for another ends with a "Not for" line that names the right one. Read it before using the component.
- A view that needs something no component does gets a new component first: its README with its job and its "Not for" line, its preview in `src/components`, its QML type in `src/qml/Strix`, and its place in this table. Then the view uses it.
- An app that shows the data of several services says where each part comes from (Source), says so when a service cannot be reached instead of showing nothing (Notice), and links into the other service where the thing lives (Reference). A program that acts is always named and looks like a program (Person with `bot`), so work by an agent and work by a person never look the same.

## Using the system in code

- Linux, the shell and every app: Quickshell. Add the `qml/` folder of the repository to the import path and `import Strix`. Every component has a QML type of the same purpose (its README says which), every token is a property of the `Theme` singleton in camelCase (`Theme.textMuted`, `Theme.space3`, `Theme.durBase` with `Theme.easeOut` as `easing.bezierCurve`), and `Label { textStyle: "caption" }` sets a type style. One `ThemeFile {}` from `Strix.Shell` keeps `Theme` on the theme the engine applied.
- HTML, the previews: load `tokens.css`, then `components/bundle.css`, then `components/bundle.js`. Components are plain HTML with `k-` classes; `Kit.hydrate(root)` wires behaviour and is safe to call again after adding markup. `Kit.theme()` is the theme on `<html data-theme>`, `Kit.onTheme(fn)` follows it, `Kit.god(id)` gives a god's name, plate caption and wallpaper; a `.k-wall[data-follow]` shows the wallpaper of the theme in use.
- Every back end: Rust, with the crate `strix-design` (`rust/strix-design/` in the repository): the tokens, the eight themes, the albums and their plates, the cycle, the lock screen rotation and the default hotkeys, without dependencies.
- The theme engine of StrixOS takes the themes as `themes/<god>/theme.toml`. Themes from outside the eight gods live in their own repositories (layout 1, see `strix-theme-template`), made with `cargo strixui pack` from one accent and one public domain engraving; the QML `Theme` shows them with their own wallpaper.
- Read a component's README before using it. Do not restyle a component from outside and do not add colours, radii, durations or curves that are not tokens.
- Hyprland, Ghostty, the splash and the installer take their values from `tokens.json` or from the theme engine; Surfaces says which.
- To reduce motion, set `Theme.reducedMotion` in QML or `data-motion="reduced"` on the root element in HTML; in HTML the system setting is respected without it.
- In QML make every window a stage (`Stage`, or `Surface { stage: true }`) and cut a panel in with `panel.engrave(x, y)` or `panel.engraveFrom(0.5, 0)` as it opens. In HTML the bundle lets presses light the rows by itself; cut a panel in with `Kit.engrave(el, x, y)`.
