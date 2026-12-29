# Motion

Everything that can move, moves. Nothing invents its own timing: every transition uses a duration and a curve from the tokens, and every moving thing is listed in the catalogue below. If it is not in the catalogue, it does not move; if it is in the catalogue, it must not appear or change without its motion.

The shell is moved by direct manipulation: it answers when you move, and what the pointer is on answers where it stands. Everything that moves is made of the same few parts (below), so a button, a panel, a message and a page answer you in one language, the same as Desktop 0 in Aperture.

## Tokens

| Duration | Value | For |
|---|---|---|
| `dur-instant` | 80ms | Press feedback, menu hover |
| `dur-fast` | 140ms | Hover, focus, tooltips, border colour |
| `dur-base` | 220ms | Tabs, dialogs, list rows |
| `dur-slow` | 360ms | Panel out of the dock, carousel, windows, workspaces, rolling numbers |
| `dur-reveal` | 640ms | Theme reveal, unlock, ring gauges |
| `dur-flip` | 460ms | Something turning over: a quick panel turning into the next one. Half to its edge, half to its other face |
| `dur-resolve` | 760ms | Something cut in like an engraving: a panel, a message, the volume mark |
| `dur-rift` | 380ms | Something going: a message folds into a hair line of light |
| `dur-loop` | 1400ms | One pass of an indeterminate line |
| `stagger` | 30ms | Delay between neighbours entering |

| Curve | Value | For |
|---|---|---|
| `ease-out` | cubic-bezier(0.2, 0.8, 0.2, 1) | Arriving |
| `ease-in` | cubic-bezier(0.5, 0, 0.9, 0.3) | Leaving |
| `ease-in-out` | cubic-bezier(0.65, 0, 0.35, 1) | Travelling from one place to another |
| `ease-spring` | cubic-bezier(0.3, 1.4, 0.5, 1) | A small overshoot on small parts |

| Motion | Value | For |
|---|---|---|
| `reach` | 260px | How far the pointer reaches: a card catches its light within a quarter of it, a press reaches rows, cards and chips within 1.6 times it |
| `wave` | 1.8px/ms | The speed of every wave: what it reaches answers when it arrives |
| `spring` | 3.6 | The one spring: everything that answers the pointer settles on it |
| `damping` | 0.3 | Its damping: a small overshoot, then rest |
| `hatch` | 6px | The pitch of the engraved lines something is cut in from |

## Direct manipulation

Every window of the shell is a stage (`Stage`, or a `Surface` with `stage: true`): it knows where the pointer is and sends a wave from every press. Every part below is the same wherever it is used.

| Part | What it does | Used by |
|---|---|---|
| Lift (`Lift`) | Answers the pointer on the one spring, in place: a card under the pointer rises without leaving its place, and a band of light follows the pointer across it. Nothing the pointer is on moves; buttons, chips, messages and the workspaces answer with their colours. | Card |
| Wave (`Stage.wave`) | Runs out from a press at `wave` px per ms. What it reaches answers when it arrives there, so a press is seen to travel. | Every press on a stage |
| Echo (`Echo`) | The answer to a wave: a row or a card lights up for a moment as the wave passes, fainter the farther away. | ListRow, SearchHit, MenuItem, HotkeyRow, Card, Chip, the pages of Settings |
| Engrave (`Engrave`, `Surface.engrave`) | Something is cut in like a copper engraving: hatched lines at 45 degrees, finest in their middles, are cut from where it was opened and widen until they close into the thing itself. `dur-resolve`, `ease-out`, after `dur-fast` for a window to be on the screen. | Nothing while `Theme.engraving` is off, as it is: the cut takes most of a second, too long for what a click opens, so a panel only arrives with its Presence (`dur-base`). Turned on, it cuts in the quick panels, the calendar, Search, the cheat sheet, the clipboard, the switcher, the tray, the question for a password, the volume mark, the player of the dock, the foot of the theme picker, the lock screen, a page of Settings, a message |
| Turn (`Turn`) | Turns over like a card: half `dur-flip` to its edge with `ease-in`, the other face from it with `ease-spring`. | One quick panel turning into another |
| Fold | Something goes by folding into a hair line of light that goes out: `dur-rift` with `ease-in`. | A message sent away |
| Strike (`KeyCaps.strike`) | Keys go down one after the other, as fingers press them, the last one longest. | A row of the cheat sheet under the pointer, the chosen hit of Search |
| Roll (`Ticker`) | A figure rolls to its new value. | The meters, the clocks |

What it costs: the cut of Engrave is a shader on the graphics card (`engrave.frag`, compiled to `engrave.frag.qsb` with `qsb --qt6`), so nothing is painted for it beforehand, and its layer exists only while it runs. A stage hands the pointer on once a frame, however often the mouse reports, so what follows it does its work once a frame at most.

## Rules

- Arriving is slower than leaving. Closing uses the same motion in reverse, one duration step faster, with `ease-in`.
- Animate transform and opacity. Width and height change only where the shape itself is the message (the thumb of a choice, theme card, progress).
- Every motion can be interrupted: a new trigger starts from the current position, never from the start.
- Things grow from where they were triggered: a panel from its dock symbol, a menu from the pointer, the theme reveal from the click.
- Lists enter row by row, `stagger` apart, at most eight rows; later rows appear with the eighth.
- Reduced motion: movement and scaling are removed, and what remains is a fade of at most `dur-fast`. Loops stop: what runs along a line stands in its middle, what breathes stays lit. The visualizer stands still. Nothing follows the pointer, no wave runs, nothing is cut in.
- Nothing moves by itself to look alive. A motion answers you, an app or the clock; the loops are the waits and the recording dot.

## Catalogue

| Element | Trigger | Property | Duration | Curve | If interrupted |
|---|---|---|---|---|---|
| Button, IconButton | hover, focus | background, border, colour | `dur-fast` | `ease-out` | reverses |
| Button, IconButton | press | scale to 0.96 (0.92 for icons), 1px down | `dur-instant` | `ease-out` | reverses |
| Button | loading | a 28% piece runs along the bottom edge | `dur-loop`, repeating | `ease-in-out` | stops with the state |
| TextField | focus | border colour, ring | `dur-fast` | `ease-out` | reverses |
| TextField | wrong input | shake, 8px, four swings | `dur-slow` | `ease-out` | restarts |
| Switch | toggle | the moon crosses the track and fills on its way | `dur-slow` | `ease-in-out` | reverses from position |
| Switch | press | the moon draws in to 90% | `dur-fast` | linear | reverses |
| Checkbox, Radio | toggle | the ring fills like the moon; under the pointer it begins | `dur-slow` | `ease-out` | reverses |
| Segmented | select | the lit thumb runs to the chosen one like a drop, its front ahead, its end after it; labels stay | front `dur-fast`, end `dur-slow` | `ease-out` | retargets |
| Tabs in a panel | select | old section out, new one slides 16px from the side of travel and fades | `dur-base` | `ease-out` | new section wins |
| Slider | drag, keys | the strokes light up to the value; around the handle they rise while it is held | `dur-base` | `ease-out` | follows |
| Progress | value | width | `dur-slow` | `ease-out` | retargets |
| Progress | unknown | an 18% piece runs along the line | `dur-loop`, repeating | `ease-in-out` | stops with the state |
| Ring | value | arc length; digits roll | `dur-reveal` | `ease-out` | retargets |
| Rolling number | value | each digit column slides | `dur-slow` | `ease-in-out` | retargets |
| List row | hover, select | background; the light glides to the chosen row (`Glide`) | `dur-fast`, glide `dur-base` | `ease-out` | reverses |
| List row | enter | 6px rise and fade, staggered | `dur-base` + `stagger` | `ease-out` | finishes |
| List row, card, chip | a press nearby | lights up for a moment when the wave reaches it, fainter the farther | `dur-fast` up, `dur-slow` back | `ease-out`, `ease-in` | restarts |
| List row | remove | fade and collapse | `dur-base` | `ease-in` | finishes |
| Card | hover | border colour; it stays where it is and a band of light follows the pointer across it | `dur-fast`, light the spring | `ease-out`, the spring | follows |
| Tooltip | hover after `dur-slow`, focus | fade and 4px rise | `dur-fast` | `ease-out` | hides at once |
| ContextMenu | open | pop from its top left corner | `dur-fast` | `ease-out` | closes |
| Dialog | open | scrim fades; dialog rises 8px from 97% | `dur-base` | `ease-out` | closes |
| Dialog | close | reverse | `dur-fast` | `ease-in` | finishes |
| Notification | arrive | slides 32px in from the right, fades, and is cut in from its right edge | `dur-slow`, cut `dur-resolve` | `ease-out` | finishes |
| Notification | dismiss, expire | folds into a hair line of light that goes out; the stack closes the gap | `dur-rift`, then `dur-fast` | `ease-in`; gap `ease-in-out` | finishes |
| Notification, critical | shown | a line drains over its lifetime | 8s | linear | pauses on hover |
| OSD | key press | line width; number | `dur-fast` | `ease-out` | retargets |
| OSD | show, hide | fade and 8px rise; showing, it is cut in from its symbol | `dur-base`, cut `dur-resolve` | `ease-out`, `ease-in` | stays while keys repeat |
| Top bar meter | new value | bar height; digits roll | `dur-slow` | `ease-out` | retargets |
| Workspace moons | switch | the light leaves one moon and fills the other | `dur-base` | `ease-in-out` | retargets |
| Workspace dot | hover | stretches from 5px to 9px | `dur-base` | `ease-in-out` | reverses |
| Quick panel of the bar | open | drops 8px and fades in, cut in from the button that opened it | `dur-base`, cut `dur-resolve` | `ease-out` | closes from position |
| Quick panel of the bar | another button while one is open | the panel turns over to the other one | `dur-flip` | `ease-in`, then `ease-spring` | the newer panel wins |
| Top bar track | new title | old fades out, new fades in | `dur-base` | `ease-out` | new title wins |
| Dock | pointer reaches the bottom edge | rises from `dock-rest` to `dock-height` and widens; content fades in `dur-fast` later | height `dur-base`, width `dur-slow` | `ease-out` | reverses from position |
| Dock | pointer leaves, after 420ms | content fades, then it sinks and narrows | `dur-base`, `dur-slow` | `ease-out` | rises again |
| Dock panel | open | scales up from the symbol that opened it and is cut in from there; content fades in `dur-fast` later | `dur-slow`, cut `dur-resolve` | `ease-out` | reverses from position |
| Dock panel | close | reverse | `dur-base` | `ease-in` | reverses |
| Dock symbol | active | lies in the light | `dur-fast` | `ease-out` | reverses |
| Dock symbols | dock opens | each rises 4px into place, `stagger` apart after `dur-fast`, at most eight steps | `dur-base` | `ease-spring` | finishes |
| Search | open (Super Space) | panel drops 8px and fades in, cut in from the top (from the rail when it stands at the side); scrim fades | `dur-base`, cut `dur-resolve` | `ease-out` | closes from position |
| Search | close | reverse | `dur-fast` | `ease-in` | finishes |
| Search | enter a group, go back | the list slides 12px in from the right, going back from the left | `dur-base` | `ease-out` | the newer level wins |
| Cheat sheet | open (Super K) | panel drops 8px and fades in, cut in from the top; scrim fades | `dur-base`, cut `dur-resolve` | `ease-out` | closes from position |
| Cheat sheet | the pointer on a row | its keys go down one after the other | `dur-instant` each, `stagger` × 2 apart, back `dur-slow` | `ease-out`, back `ease-spring` | restarts |
| Cheat sheet | close | reverse | `dur-fast` | `ease-in` | finishes |
| Clipboard, switcher, tray, password question | open, close | like the cheat sheet, cut in from where they come from (the switcher and the question from their middle, the tray from its symbol) | `dur-base`, `dur-fast` | `ease-out`, `ease-in` | reverses from position |
| Cheat sheet | edit a row | the sheet closes, Settings opens at the row; the row is marked in `accent-soft` and fades back | `dur-slow` | `ease-out` | finishes |
| Hotkeys | record keys | the key field turns to the accent and its prompt pulses until keys are pressed | `0.9s` per pulse | `ease-in-out` | Esc cancels |
| Search | typing | results update in place, no motion; the light follows the chosen row, and its keys go down one after the other | none | none | none |
| Carousel | browse | row slides; old middle narrows, new one widens; name rises in | `dur-slow` | `ease-in-out` | retargets |
| Theme card | hover | brightness | `dur-fast` | `ease-out` | reverses |
| Theme picker | open, close | fades; the plates rise into place in a wave that runs out from the chosen one, the plate below is cut in from its top | `dur-base`, plates `dur-slow` each | `ease-out`, `ease-in` | reverses from position |
| Theme | apply | the picker fades away over the desktop, which shows the new plate already | `dur-base` | `ease-in` | finishes |
| Wallpaper | the plate changes by itself (the cycle, a command) | the new plate fades in over the old one and the colours turn over with it in 24 steps, the lens steps back while it does; while the lock screen or the picker covers the desktop it changes at once | `dur-reveal` | `ease-in-out` | finishes, the next change waits |
| Lock screen | lock | the plate of the machine and its colours; wallpaper dims and softens; the column is cut in from the owl while its parts rise in turn | `dur-reveal`, `dur-slow` | `ease-out` | finishes |
| Lock screen | unlock | column fades and moves 24px left; wallpaper sharpens | `dur-slow`, `dur-reveal` | `ease-in`, `ease-out` | finishes |
| Lock screen | wrong password | field shakes; message appears | `dur-slow` | `ease-out` | restarts |
| Owl on the lock screen | after the column arrives, then every 6 to 12 s, and at a wrong password | both lids close and open; at a wrong password the beak turns red | 40ms, `dur-instant` + 40ms, 40ms; the beak `dur-fast` | steps | finishes |
| Owl (`StrixMark`) | how far something is | the line between whole and points moves to the new place; the points stand still and grow or shrink where they are | `dur-slow` | `ease-out` | goes on from where it is |
| Owl | waiting, nobody knows how long | the line runs to the right, a second one follows it and leaves points behind, and it comes in again from the left | four times `dur-loop`, repeating | slow at both ends | ends its round |
| Owl | the first start of an app (`once`) | the points grow, the line comes in, the lids open | 1.7 times `dur-loop` | slow at both ends | finishes |
| Owl | turns into a sign, or a sign into another | its parts move there, never a cross-fade: the beak first, the eyes after it, what grows out of them last. `points`: the line leaves to the left and all of it changes as points. `blink`: the lids close and open as something else | 0.64 times `dur-loop`; `points` 1.07, `blink` 0.71 | a little too far and back | goes on from where it is |
| Sign | has arrived, or `act()` | its gesture, once: the gear turns, the bell swings, the shackle of the lock snaps in. The thing moves, the eye stays calm | 0.79 times `dur-loop` | each its own | the next change goes on from it |
| Butler (`StrixButler`) | greets, has done something, something went wrong | once: he raises his hat; he bows; the monocle falls out on its cord, swings and is put back | 2.2s, 2s, 4.7s | each its own | the next mood goes on from it |
| Butler | listens, thinks, talks | the points on his right only: they pull towards the glass; a light goes around in them; his monocle glows and rays run out of his edge as loud as the voice is | until the next mood, there and back `dur-slow` | linear, the loudness smoothed over 60ms | goes over into the next |
| Butler | falls asleep | the hat sinks over his eyes, then nothing moves | 1.1s | slow at both ends | goes over into the next |
| Butler | appears | gold dust circles the monocle and sits down on the net, then the left melts into the whole | 3.2s | `ease-out` for each grain | finishes |
| Butler | becomes the owl, or comes back | one of three, out of a shuffled bag: the brim swings up into the ears; the head turns once around under the hat; the hat drops over the face and rises from another one | 1.9s, 2.1s, 2.5s | a little too far and back | runs back the way it came |
| Butler | `breathes`, and only then | the points swell and sink, he blinks, a streak of light crosses the glass | repeating | slow at both ends | stops |
| Visualizer | sound | bar heights | `dur-fast` | linear | follows |
| Cursor in a terminal | idle | blink | 1.1s | steps | none |
| Badge, count | new number | bumps to 125% and settles | `dur-slow` | `ease-spring` | restarts |
| Symbol | name changes in place (play to pause, copy to check) | pops from 60% and fades in | `dur-base` | `ease-spring` | restarts |
| Notification symbol | arrived | plays its symbol motion once, after the slide | see Symbols | see Symbols | finishes |
| Recording dot | recording | breathes between 100% and 35% | `dur-loop` | `ease-in-out` | stops with recording |
| Overview | open (Super O) | the workspaces come in a wave that runs out from the one shown, each rising 12px from 92%; under the pointer one shows its border | `dur-slow` each | `ease-out` | finishes |
| Settings | another page | the page comes in 12px from its side in the list and is cut in from there | `dur-base`, cut `dur-reveal` | `ease-out` | the newer page wins |
| Clock of the desktop | the minute changes | rolls to the new time | `dur-slow` | `ease-out` | the newer time wins |
| Window | open | pops from 86% and fades in | `dur-slow` | `ease-out` | closes |
| Window | close | shrinks to 86% and fades out | `dur-base` | `ease-in` | finishes |
| Window | move, resize, retile | position and size | `dur-slow` | `ease-in-out` | retargets |
| Window | focus change | border eases to `border-active`, the others dim | `dur-slow` | `ease-in-out` | retargets |
| Workspace | switch | windows slide sideways 20% with a fade | `dur-slow` | `ease-in-out` | retargets |
| Special workspace | toggle | slides vertically with a fade | `dur-slow` | `ease-out` | reverses |
| Shell layers | appear, disappear | fade | `dur-fast` | `ease-out` | reverses |
| Boot splash | start | the owl fades in all in points, and the line between whole and points moves as far as the start is | 0.5s fade, then with the start | `ease-out` | none |
| Boot splash | shut down | the owl closes its lids | 0.4s | steps | none |

## Symbols

A symbol plays a small motion of its own when the pointer reaches the control that holds it (IconButton, Button, list row, menu item, search hit, segment), and when a keyboard focuses an IconButton. It plays once per arrival and never loops. Turns end on a symmetry of the shape (the gear by three teeth, the sun by two rays, plus and x by a quarter), so the symbol never turns back and a second hover keeps turning from where it stands. Under reduced motion symbols stand still.

| Motion | Symbols | What moves | Duration | Curve |
|---|---|---|---|---|
| turn | `settings` 180°, `sun` `plus` `x` 90°, `refresh-cw` 180°, `rotate-cw` `disc-3` 360° | rotation, adding up | `dur-slow`, 180° and more `dur-reveal` | `ease-spring` |
| ring | `bell` | swings from its top: 20°, -15°, 8°, rest | `dur-slow` | in-out |
| shake | `lock`, `triangle-alert`, `circle-alert` | three swings sideways, 2.5px | `dur-slow` | `ease-out` |
| rock back | `undo-2`, `history`, `moon`, `moon-star`, `trash-2` | tips back 26° and returns | `dur-fast`, then `dur-slow` | `ease-out`, then `ease-spring` |
| sway | `palette`, `pipette`, `pencil`, `swatch-book`, `wallpaper`, `gauge`, `cloud-sun` | tilts 16° and returns | `dur-fast`, then `dur-slow` | `ease-out`, then `ease-spring` |
| zoom | `search`, `camera`, `scan`, `scan-line` | grows to 122% with a -12° tilt and returns | `dur-fast`, then `dur-slow` | `ease-out`, then `ease-spring` |
| blink | `eye`, `eye-off` | closes to 10% height and opens | `dur-instant`, then `dur-fast` | in, then out |
| nudge | arrows, chevrons, `skip-*`, `log-out`, `download`, `thermometer` | 3px the way it points and back | `dur-fast`, then `dur-slow` | `ease-out`, then `ease-spring` |
| press | `power`, `play`, `pause`, `square` | presses in to 78% and springs back | `dur-instant`, then `dur-slow` | `ease-out`, then `ease-spring` |
| flicker | `zap` | the line flickers twice | `dur-base` | linear |
| pulse | `wifi`, `bluetooth`, `volume-2`, `music` | breathes out to 120% once | `dur-fast`, then `dur-slow` | `ease-out`, then `ease-spring` |
| lift | every other symbol | rises 2.5px and settles | `dur-fast`, then `dur-slow` | `ease-out`, then `ease-spring` |

Under the pointer a symbol also takes a colour, in `dur-fast` with `ease-out`: the colour of what it means where it has a meaning, otherwise the light of the sky (`Theme.light`). Not where it sits on the light (a primary button), there it keeps `on-light`.

| Colour | Symbols |
|---|---|
| `error` | `power`, `log-out`, `trash-2`, `x`, `circle-alert` |
| `warning` | `zap`, `triangle-alert`, `bell`, `sun`, `cloud-sun`, `thermometer`, `lock` |
| `success` | `plus`, `check`, `download`, `hard-drive-download`, `play`, `refresh-cw`, `rotate-cw`, `arrow-right` |
| `info` | `wifi`, `bluetooth`, `info`, `search`, `eye`, `eye-off`, `moon`, `moon-star`, `cloud`, `volume-2`, `music` |
| the light | every other symbol |

In QML bind `hovered` of the Icon to its control (`Icon { hovered: control.hovered }`) and set `tinted: false` on the light; the components here already do. In HTML the bundle plays them on `:hover` of `.k-iconbtn`, `.k-btn`, `.k-row`, `.k-hit`, menu items and segments.

## Compositor

The same tokens as a Hyprland configuration. Speeds are in tenths of a second, so 360ms is 3.6.

```lua
hl.curve("ease-out",    { type = "bezier", points = { {0.2, 0.8}, {0.2, 1} } })
hl.curve("ease-in",     { type = "bezier", points = { {0.5, 0}, {0.9, 0.3} } })
hl.curve("ease-in-out", { type = "bezier", points = { {0.65, 0}, {0.35, 1} } })
hl.curve("ease-spring", { type = "bezier", points = { {0.3, 1.4}, {0.5, 1} } })

hl.animation({ leaf = "windowsIn",        enabled = true, speed = 3.6, bezier = "ease-out",    style = "popin 86%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 2.2, bezier = "ease-in",     style = "popin 86%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 3.6, bezier = "ease-in-out" })
hl.animation({ leaf = "fadeIn",           enabled = true, speed = 3.6, bezier = "ease-out" })
hl.animation({ leaf = "fadeOut",          enabled = true, speed = 2.2, bezier = "ease-in" })
hl.animation({ leaf = "fadeSwitch",       enabled = true, speed = 2.2, bezier = "ease-out" })
hl.animation({ leaf = "fadeShadow",       enabled = true, speed = 2.2, bezier = "ease-out" })
hl.animation({ leaf = "fadeDim",          enabled = true, speed = 2.2, bezier = "ease-out" })
hl.animation({ leaf = "border",           enabled = true, speed = 3.6, bezier = "ease-in-out" })
hl.animation({ leaf = "layersIn",         enabled = true, speed = 1.4, bezier = "ease-out",    style = "fade" })
hl.animation({ leaf = "layersOut",        enabled = true, speed = 1.4, bezier = "ease-in",     style = "fade" })
hl.animation({ leaf = "fadeLayersIn",     enabled = true, speed = 1.4, bezier = "ease-out" })
hl.animation({ leaf = "fadeLayersOut",    enabled = true, speed = 1.4, bezier = "ease-in" })
hl.animation({ leaf = "fadePopupsIn",     enabled = true, speed = 1.4, bezier = "ease-out" })
hl.animation({ leaf = "fadePopupsOut",    enabled = true, speed = 1.4, bezier = "ease-in" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.6, bezier = "ease-in-out", style = "slidefade 20%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.6, bezier = "ease-out",    style = "slidefadevert 20%" })
```

Shell layers only fade at the compositor level, because the shell animates its own surfaces (a panel growing out of the dock is drawn by the shell, not by Hyprland). Window geometry to match: border 1px, rounding 18, both borders `background`, the colour of the frame (the light on the edge of a window of the shell is drawn by the shell), shadow range 22 with the colour of `shadow-window`, inactive opacity `dim-inactive`.
