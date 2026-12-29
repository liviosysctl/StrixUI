Strix is a NixOS-based system with its own desktop. Its look is a dark study at night: old prints and paintings of dusk, mountains, sea and sky as the ground, near-black plates with soft corners, and one light on everything, the sun or the moon that stands in the picture. The type is a tall narrow face for names and figures and a plain one for everything that is read. It is dark and quiet; the picture carries it.

This system is the single source for that look on every surface: the desktop shell (bar, dock, lock screen, greeter, theme picker, search, notifications), the Linux apps (settings, the store, the graphical installer), the terminal, the boot splash and the text installer. Every own program has its back end in Rust and its front end in Quickshell (QML); an HTML bundle of the same components draws the previews. Surfaces lists what each one takes.

## Principles

- Old and exact. The mood comes from the prints, the light and the large type. The work is done in a plain grotesque. Never mix the roles: nothing you operate is set in the large face, and nothing that sets the mood is set in the grotesque.
- One light. The sun or the moon of the picture shines on all of it: the edge of a plate that looks at it is lit, and a little of the light lies on the plate there. A fine field of dots lies in the plate and is not seen at rest: a wave of light goes through it once as the plate opens, and the dots come up around the pointer and run out from a press (`Dust`). Whatever is on, chosen or under the hand is lit by the same light. Its colour goes with the hour: `light-day` while the sun stands high, `light-low` near the horizon, `light-dusk` in the red of the evening, `light-moon`, and `light-stars` when neither is up; the picture tints it, a third of the way to its own colour (`light-tint`). What is chosen, on, or the one main action takes the light further into that colour (`light-glow`, in QML `LightFall.glow`); a thin mark, such as the end of a ruler, a curve, a caret or a lit symbol, is `accent-text` itself. `on-light` is what is written on it.
- The colour of the picture. `accent` is the colour of the plate on the desktop and stands on what is chosen, alive or worth seeing: a figure, a stroke, the first curve, running progress. `second` is its quieter partner for the second kind of thing. On one screen it is plain that there is a colour, and it stays calm: marks, lines and figures carry it, never long text and never every label.
- Red is for wrong. `alert` is Strix red, the same in every album: wrong, dangerous, or being recorded right now. The accent never says that.
- Soft, not heavy. Text is 17px and never smaller than 13.5px, everything that is pressed is 36px high, lines are one pixel, corners are 12px, and 20px on the plates that hold their content with padding. No corner is sharp and no control is thick. When in doubt, leave more room around it.
- One sheet. The frame around the picture (a thin stretch in the middle of every side, the top bar in the upper one) and everything that floats are the same dark sheet, `background` and `surface` in one colour. A panel grows out of the frame and is one piece with it: where they meet, the corner bends the other way. Only a plate that floats free has a shadow.
- Light, not fills. State is shown with light, a line or a word before it is shown with a filled box. The one filled control of a view is its main action, a plate of light.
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
- Plate captions name the work, then who made it and when: "Nocturne, Venice. Whistler, 1879 to 1880". Where a source or a date is not certain, the caption says so.
- Never use emoji, anywhere, including sample text, notifications and terminal output.
- Never set labels in capitals with letter-spacing, never separate items with a middle dot, never draw a coloured box around a statement, never stripe table rows, and never use green, yellow and red together as a status code.
- The system's name appears only where a person reads it. Component and class names are neutral (`k-`, `Kit`), so the name can change in one place.

## Colour

- Ground: `background` for the frame, the splash and the installer; `surface`, the same colour, for windows, panels and cards; `surface-raised` for what lies on them; `surface-sunken` for wells. What lies on a plate takes no colour of its own but the text colour, thin: `lay-row` under the pointer, `lay-chosen` for the chosen row (with the light on it), `lay-field` and `lay-field-over` for what is typed into or pressed, `lay-line` between two rows.
- Text: `text` for what must be read, `text-muted` for secondary text and resting symbols, `text-faint` only for placeholders, line numbers, timestamps and the `::` separator.
- Light: `light-day` to `light-stars`, with `on-light` on top. In QML `Theme.light` is the light of the moment, mixed from them and tinted by the picture; parts take it through `Lit`, `Phase`, `Ruler` and `Letters`, never by a colour of their own.
- The accent as a fill is `accent`, with `on-accent` on top (white on the dark accents, near-black on the light ones). The accent as text or as a symbol is `accent-text`; `accent` itself is not meant to be read as text. Hover and press of an accent fill are `accent-hover` and `accent-pressed`.
- The second colour is `second` as a fill or a line, `second-text` as text or a symbol, `second-soft` as a quiet ground.
- What is wrong, dangerous or recorded right now is `alert`, with `alert-hover`, `alert-pressed`, `on-alert`, `alert-text` and `alert-soft` as for the accent. It is Strix red in every album.
- Lines: `border` for decorative lines and inactive windows, `border-active` for the accent as a line, `border-strong` for a line that sets something off (a badge, a tooltip), `text-faint` where a line carries meaning by itself (the ring of a radio button, the line of a password field), `line` for the cream line work of the wallpaper, bracket frames and the edge of the chosen theme card.
- Status is always a word or a symbol first. `error`, `warning`, `success` and `info` are muted and are used as text or a 1px border, never as a filled area.
- Focus is `focus-ring` on every control: a 2px gap in `background`, then 2px of `focus`. Never the browser's blue.
- Code uses the `syntax-` tokens; charts use `chart-1` to `chart-5` in order, and `chart-1` is the series that matters.
- The terminal uses the `term-` tokens. They are quieter than usual on purpose, so the cursor in the accent and a red error stay the loudest things in a window.

### The theme engine

The ten required colours of `theme.toml` have the same names here: `background`, `surface`, `border`, `text`, `text-muted`, `accent`, `on-accent`, `focus`, `error`, `warning`. Every other colour token is an extra colour under the same name. `term-background`, `term-foreground`, `term-cursor`, `term-selection` and the sixteen `term-` colours map to the keys of the `terminal` table without the prefix. All contrast rules of the engine hold: text 4.5:1 on background and surface, focus 3:1, terminal text 4.5:1.

### Themes: one per album

Strix shows a plate of an album. An album is a set of plates and a theme: it has an `accent` and a `second` colour, taken from what its pictures are, and a plate that is something else (a sunset among moonlit rivers) has its own two. The theme picker (Super G) leafs through the albums and their plates, and choosing a plate sets the wallpaper and its colours at once. Nocturne is the first and the default. `data-theme="<album>"` on the root (or on any element) switches to an album in the colours of its first plate, `data-theme="<album>-<plate>"` to one of its plates. The desktop changes by itself to another plate of its album every 10 minutes (`theme-cycle`) unless the plate is kept in the theme picker; the colours turn over with the picture.

On the plate stands the lens: a circle in which the plate is brighter, in the middle of the screen or where the plate puts it. It is the status line of the desktop and its voice: a running job draws on its edge, the assistant listens, thinks and speaks there, and only then does it take the accent. The widgets of the desktop stand on a grid of `grid-cell`; each covers whole cells, can be put on, taken off, moved and sized, and their layout is plain data that the person or the assistant writes.

| Album | `accent` | `second` | Pictures |
| --- | --- | --- | --- |
| Nocturne | `#c19f66` | `#7797ae` | 12 Dusk and weather in etching, lithotint and mezzotint. |
| Alpenglow | `#ec907e` | `#9b8cbe` | 12 Mountains in the last and the first light, by the painters who climbed after it. |
| Tides | `#79adc5` | `#d0b289` | 12 The sea in paint and print, from a flat calm under the moon to a storm. |
| Firmament | `#6fc4b8` | `#e07a52` | 12 Auroras, comets and eclipses, as those saw them who drew at the telescope. |

- From the two colours of a plate follow the accent family (`accent`, `accent-hover`, `accent-pressed`, `accent-soft`, `accent-text`, `on-accent`, `focus`, `border-active`), `second`, `second-soft` and `second-text`, the keywords, types, strings, numbers and constants of code, four of the five series of a chart, and `term-cursor` and `term-selection`. Everything else is shared, so text, status and the alert read the same on every plate.
- The grounds (`background`, the surfaces, `border`) follow the album, never the plate: an album may tint them faintly (`ground`, a hue), and a turn of the plates leaves the sheet as it is.
- The colours are deep and muted, like leather, brass, ink and old bindings, or like the paint of the picture: an OKLCH chroma between 0.05 and 0.13, so none is pure or bright. Only Strix red (`alert`) stays at full strength, and it always means that something is wrong, dangerous or being recorded: an accent keeps its distance from it.
- The two colours are chosen by hand in `src/design/albums.json`; the rest is derived in OKLCH by `cargo strixui build`, and `cargo strixui check` checks every pair of every plate, dark and light: text 4.5:1 on all grounds, `accent-text`, `second-text` and `alert-text` 4.5:1 on the grounds and on their own quiet ground, `on-accent` 4.5:1 on all three fills, `focus`, `second` and the accent fill 3:1, and that accent, second and alert are three colours to the eye.
- A light accent carries near-black text, a dark one white. Use `on-accent`, never a fixed white.
- `error` stays red on every plate; where the accent itself comes near red it turns to vermilion. Status is always a word first.

## Type

- Three families, three jobs. `sans` (Barlow) is the interface: everything that is read and pressed. `serif` (Big Shoulders Display; the name of the token is older than the face) is the voice: titles, dates, theme names, large figures, the clock. `mono` (IBM Plex Mono) is the terminal and code. Numbers are lining and tabular everywhere.
- All three are licensed under the SIL Open Font License and are shipped with every surface, so every surface renders the same.
- Use the styles by name. Large face: `display` (the time on the desktop, the lock screen and the splash), `clock`, `emblem` (theme names, the figure of a widget), `title-lg`, `title`, `subtitle`, `aside`. Interface: `heading`, `body`, `label`, `value`, `caption`, `micro`, `motto`, and `code` for paths, addresses and commands in a view.
- `display`, `clock` and `emblem` are for one or two words that are a name, or a figure. Never a sentence, never a label.
- Emphasis is weight 600. No italics, no underline, no colour for emphasis.
- Never set the large face below 25px, and never use it for controls, values, list rows or the second line of a row: that line is `caption`. Nothing that is read is smaller than `micro`.
- The wordmark is the name in `display` or as `.k-wordmark`. The symbol is the owl: two eyes under slanted lids and a beak, whole on its left and made of points on its right that get smaller, as if the light stood on the left. Ink is `light`, the beak is the accent. In QML it is `StrixMark`, for pictures it is in `assets/Logo` (`strix-owl.svg` in the red of Strix, `-<album>` for every album, `-plain` in one colour). Use it as it is; do not draw another symbol or a monogram.
- The line between whole and points can move, and that is how Strix shows how far something is: on the left nothing is done, on the right all of it. Beside it stands no ring and no bar. The lids are the mood: asleep, waking, awake, wide open. A red beak says that something went wrong.
- The owl turns into a sign where a part of Strix speaks: at the head of a page, in a notification of the system, on an empty page, while an update or a backup runs. Its left eye always stays the eye of the owl, the right one becomes the thing, and the beak is the part in the accent. A sign never stands in a row with the line symbols (Symbols), and never takes the place of one on a button.
- The size picks the drawing: fine points above 64 pixels, coarse ones (`-mid`) from 29 to 64, and up to 28 the right half in half the strength (`-small`). `-whole` and `-points` are for a surface without QML that has to show how far something is: the one is cropped against the other at the line.
- To add a sign, give it an entry in `src/logo/signs.json`: the paths `left`, `leftPupil`, `right`, `rightPupil` and `beak` in a box of 200 by 200, and `lines`, `pieces`, `holes` or free room (`roomLeft`, `roomBeak`) if it needs them. After `cargo strixui build` `StrixMark { sign: "name" }` shows it and bends into it from every other; what it does when it has arrived is one line in `ACTS` of `src/qml/Strix/mark.js`. Its pictures in `src/logo/signs/` are drawn outside; `cargo strixui logo <folder>` takes them and the data over together.
- The butler (`StrixButler`) is not a second symbol. He stands only where he speaks himself: whole on his left and points on his right like the owl, his hat band in the accent. He holds himself, he has no mouth that moves, and while he talks the light of his monocle and the rays of his points carry the voice. He becomes the owl and comes back in one go; a picture that is half of each is never shown standing. His drawing is `src/logo/butler.json`, his pictures are `strix-butler.svg`, `-mid` and `-small` in `assets/Logo`.
- The motto "nocte vigilat" sits under the wordmark in `motto`: lowercase, never spaced out. It appears on the lock screen, the greeter, the splash, About and system info, nowhere else.

## Ornament

- `.k-rule` is a hair line with a small open lozenge in the middle, as between the parts of an old title page. Use it once in a view to part the mood from the matter: under the wordmark, between the date and the weather, above the update card.
- `.k-plate` names a picture in one line of `caption`, in the form "Nocturne, Venice. Whistler, 1879 to 1880". The screens of the desktop do not show it: where a picture comes from belongs in the repository, not on the screen.
- InfoBlock's double-line brackets are the only frame. Use them for system facts, once per view.
- That is the whole stock of ornament. No flourishes, corner pieces, drop caps or borders made of pattern.

## Space, shape and depth

- One scale. Spacing steps are 4, 8, 12, 18, 26, 36, 52 and 68 (`space-1` to `space-8`), and no measure lies between them. A plate stands `space-2` from the frame and from the next plate; buttons that belong together stand `space-1` apart. A plate pads by `space-2` around rows and controls, by `space-3` or `space-4` around text, and a window by `space-5`. A row or a button pads by `space-2` beside a symbol and `space-3` beside words alone; a symbol and its word stand `space-2` apart.
- Windows sit `space-2` apart and `space-2` from the screen edge and the top bar. Keep the gaps even; the engraving should show between windows.
- Three corners. `radius-md` (12px) for every control and for windows: buttons, fields, list rows, wells, the buttons of the top bar. `radius-lg` (20px) for the plates that hold their content with padding: widgets, panels, dialogs, notifications, the cards and the tray of the theme picker. `radius-sm` (7px) for the marks that stand inside them: key caps and badges. `radius-pill` is only for what is round: the switch, the checkbox, radios, count badges and progress. A plate that holds controls close to its edge (a step or a step and a half away: the search, a quick panel, the clipboard, the calendar under the clock) rounds its corners by `radius-md` plus that distance, so they run parallel to the corners inside; in QML that is `Surface { inset: Theme.space2 }`. A plate whose content stands further in takes `radius-lg`.
- Every border and track is `line-hair` (1px). Only the filled part of a progress line or ring is `line-bold` (2px).
- Shadows are soft and dark: `shadow-pop` under toolbars and tooltips, `shadow-window` under windows, `shadow-panel` under widgets, dialogs and menus. A panel that grows out of the frame has none. Only a moon (`Phase`) has a glow.
- Sizes: everything that is pressed or typed into is `control` (36px) high: buttons, fields, list rows, the buttons of the top bar. The marks are `mark` (20px): key caps, badges, the checkbox. The switch is 46 by 26. A symbol is `icon` (18px), everywhere. The top bar is `bar-height` (42px).

## Wallpaper and imagery

- Wallpapers are prints and paintings that show a place and its weather. The picture fills the screen and its edge never shows. It is greyed a little and darkened, every plate to the same depth, so glass and text read alike on all of them. The light variant shows the same picture, or a light one of its own where a plate brings it.
- The frame around the picture is `background`, 8px deep, and covers about two thirds of every side; its ends run out into the edge of the screen in a long curve, so the corners belong to the picture. The light lies on its inner edge as on every plate. It is only to be seen: nothing on it is pressed.
- The plates are in the Wallpapers asset group, album by album: Nocturne, the default, has twelve prints by Whistler, Rembrandt, Palmer, Turner, Lalanne, David Lucas after Constable and a charcoal by Appian, from the open-access collection of the Metropolitan Museum of Art (public domain). Alpenglow has twelve pictures of the Alps in their own colours, by Bierstadt, Turner, Segantini, Descourtis after Wolf, Hodler, Courbet, Gérôme, Ruskin and Deshayes. Tides has twelve pictures of the sea, from a flat calm to a storm, in the colours of their painters: Whistler, Balke, Lane, Monet, Courbet, Turner, Hiroshige, Hokusai, Moran, Homer, Durand and Ryder, from the open-access collections of six museums (public domain or CC0). Firmament has twelve printed sheets of the sky, auroras, comets, eclipses and planets, as they were drawn at the telescope. The lock screen and the greeter show the album of the machine with its first plate. The group's README gives title, maker, date, source and licence for each.
- Crop so that nothing bright lies along the top 110px and the bottom 90px of a wallpaper: the bar and the dock stay readable.
- Under the lock screen and the theme picker the wallpaper is dimmed to `dim-wallpaper` and softened slightly.
- Add an album or a plate only from a collection that states public domain or CC0, treated the same way, with its two colours, source and licence in `src/design/albums.json`. An album is one subject and one mood, and its accent lies far enough in hue from the others to be told from them. No photographs, no characters, no artwork of other projects.
- `Kit.wallpaper()` still returns the plain star chart drawn with the tokens (cream lines and the disc, no picture). It is the fallback where a picture cannot be shipped: the boot splash and the installer.

## Help and hotkeys

- The interface does not explain itself in sentences. No component carries a line such as "Enter applies, Esc closes" or "drag to move".
- The cheat sheet explains the keys, all in one place: Super K opens it over the desktop, with every hotkey in groups, a filter, and a direct way into Settings › Hotkeys, where every binding can be changed and new ones added.
- A single key chip (`.k-kbd`) may stand next to a control where one key matters and is not obvious: Esc in Search, K for "Keep this theme" in the theme picker. Never more than one or two in a view, and never with a sentence around them.
- In the design system's own previews, a note that only exists to try the preview (a demo password, a faster clock) starts with "Preview only" and sits small and faint in a corner. It is not part of the design.

## Symbols

- Symbols are Lucide (ISC licence), bundled with the system: 24px grid, drawn thin at a 1.25 stroke, round caps, in the current text colour. In QML `Icon { name: "wifi" }` (the `Icons` singleton lists the names), in HTML `<i class="k-icon" data-icon="wifi"></i>` (`Kit.icons` lists them).
- Size: `icon` (18px) everywhere; only the symbol inside a badge is smaller.
- A symbol stands alone only where its meaning is certain (power, search, close, Wi-Fi, sound). Otherwise it sits beside a word, or carries a Tooltip.
- No emoji, no coloured symbols, no symbols as decoration.

## Layout of the shell

- The top bar is the upper side of the frame, where it is deeper. Its chips stand on it without a plate of their own, and chips that belong together stand closer (`ChipGroup`). Left: search, the clock (only its symbol while the clock of the desktop shows the time), CPU and memory. Middle: the workspaces, as small moons. Right: the state of the machine (network, Bluetooth, sound, battery, a recording, the microphone), then the tray, staying awake, the bell with its count and power. What is playing is in the dock. A panel hangs from the frame (`Panel`, `Panel.joins`): it grows out of the bar, one piece with it.
- The dock is for doing, and it is part of the bottom edge of the screen. At rest nothing of it shows. When the pointer reaches the bottom edge it rises out of the frame to one row of controls and its margin (44px) and widens to show settings, the date with the weather, media, Wi-Fi, Bluetooth, sound and about. Each symbol lets its panel grow out of it. It never floats above the edge.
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
| On or off, done or not | Switch, CheckBox (a `Phase` that fills) | a filled box |
| A value on a range | Slider (`Ruler`) | Progress |
| The state of a view: offline, an error, done | Notice | Notification, a coloured box |
| A view with nothing in it yet | EmptyState | Notice |
| Where the data comes from and how fresh it is | Source | Badge |

- The README of every component that can be mistaken for another ends with a "Not for" line that names the right one. Read it before using the component.
- A view that needs something no component does gets a new component first: its README with its job and its "Not for" line, its preview in `src/components`, its QML type in `src/qml/Strix`, and its place in this table. Then the view uses it.
- An app that shows the data of several services says where each part comes from (Source), says so when a service cannot be reached instead of showing nothing (Notice), and links into the other service where the thing lives (Reference). A program that acts is always named and looks like a program (Person with `bot`), so work by an agent and work by a person never look the same.

## Using the system in code

- Linux, the shell and every app: Quickshell. Add the `qml/` folder of the repository to the import path and `import Strix`. Every component has a QML type of the same purpose (its README says which), every token is a property of the `Theme` singleton in camelCase (`Theme.textMuted`, `Theme.space3`, `Theme.durBase` with `Theme.easeOut` as `easing.bezierCurve`), and `Label { textStyle: "caption" }` sets a type style. One `ThemeFile {}` from `Strix.Shell` keeps `Theme` on the theme the engine applied.
- HTML, the previews: load `tokens.css`, then `components/bundle.css`, then `components/bundle.js`. Components are plain HTML with `k-` classes; `Kit.hydrate(root)` wires behaviour and is safe to call again after adding markup. `Kit.theme()` is the plate named on `<html data-theme>`, `Kit.onTheme(fn)` follows it, `Kit.plate(id)` gives its name, caption and wallpaper; a `.k-wall[data-follow]` shows the picture in use.
- Every back end: Rust, with the crate `strix-design` (`rust/strix-design/` in the repository): the tokens, the albums with their themes and plates, the cycle and the default hotkeys, without dependencies.
- The theme engine of StrixOS takes the themes as `themes/<album>/theme.toml` and the albums as `albums.json`. Themes from outside live in their own repositories (layout 1, see `strix-theme-template`), made with `cargo strixui pack` from one accent and one public domain engraving; the QML `Theme` shows them with their own wallpaper.
- Read a component's README before using it. Do not restyle a component from outside and do not add colours, radii, durations or curves that are not tokens.
- Hyprland, Ghostty, the splash and the installer take their values from `tokens.json` or from the theme engine; Surfaces says which.
- To reduce motion, set `Theme.reducedMotion` in QML or `data-motion="reduced"` on the root element in HTML; in HTML the system setting is respected without it.
- In QML make every window a stage (`Stage`, or `Surface { stage: true }`) and cut a panel in with `panel.engrave(x, y)` or `panel.engraveFrom(0.5, 0)` as it opens. In HTML the bundle lets presses light the rows by itself; cut a panel in with `Kit.engrave(el, x, y)`.
