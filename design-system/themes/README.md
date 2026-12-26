# Themes for the theme engine

One folder per album, each with a `theme.toml` in format 1 of the StrixOS theme engine (`themes/README.md` in the strixos repository). The first is the default.

| Id | Name | Pictures |
|---|---|---|
| `nocturne` | Nocturne | Dusk and weather in etching, lithotint and mezzotint. |
| `alps` | Alpenglow | Mountains in the last and the first light, by the painters who climbed after it. |
| `tides` | Tides | The sea in paint and print, from a flat calm under the moon to a storm. |
| `sky` | Firmament | Auroras, comets and eclipses, as those saw them who drew at the telescope. |

- Two variants each, `dark` and `light`, in the colours of the first plate of the album. `plates.<plate>.<variant>` holds what another plate has of its own.
- The ten required colours (`background`, `surface`, `border`, `text`, `text-muted`, `accent`, `on-accent`, `focus`, `error`, `warning`) have the same names in the design system. Every other colour token follows as an extra colour under its own name, so the engine passes all of them on in `/run/strix/theme/tokens.json`, where the QML module reads them.
- `terminal` holds the `term-` colours without the prefix.
- The pictures are in `assets/Wallpapers/`; which plate an album has, and in which order, stands in `albums.json`.
