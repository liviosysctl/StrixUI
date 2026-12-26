# Wallpapers

The plates of the albums, each `<album>-<plate>.jpg`, 2560 by 1440, made by `cargo strixui wallpapers` from the scan at its full resolution. Every picture is in the public domain or CC0, and the collection it comes from says so.

- `nocturne-battersea.jpg`: Nocturne, Nocturne. James McNeill Whistler, Nocturne: The Thames at Battersea, lithotint, 1878. The Metropolitan Museum of Art 17.3.159, public domain.
- `nocturne-trees.jpg`: Nocturne, The Three Trees. Rembrandt van Rijn, The Three Trees, etching, engraving and drypoint, 1643. The Metropolitan Museum of Art 29.107.31, public domain.
- `nocturne-venice.jpg`: Nocturne, Nocturne, Venice. James McNeill Whistler, Nocturne, etching and drypoint, 1879 to 1880. The Metropolitan Museum of Art 17.3.86, public domain.
- `nocturne-limehouse.jpg`: Nocturne, Limehouse. James McNeill Whistler, Limehouse, lithotint, 1878. The Metropolitan Museum of Art 17.3.158, public domain.
- `nocturne-tower.jpg`: Nocturne, The Lonely Tower. Samuel Palmer, The Lonely Tower, etching, 1879. The Metropolitan Museum of Art 1986.1232.2, public domain.
- `nocturne-weymouth.jpg`: Nocturne, Weymouth Bay. David Lucas after John Constable, Weymouth Bay, mezzotint, 1830. The Metropolitan Museum of Art 27.4.27, public domain.
- `nocturne-evening.jpg`: Nocturne, Summer Evening. David Lucas after John Constable, Summer Evening, mezzotint, 1829. The Metropolitan Museum of Art 38.23.4, public domain.
- `nocturne-spring.jpg`: Nocturne, Spring. David Lucas after John Constable, Spring, mezzotint, 1829. The Metropolitan Museum of Art 26.67.2, public domain.
- `nocturne-ploughman.jpg`: Nocturne, The Early Ploughman. Samuel Palmer, The Early Ploughman, etching, begun before 1861. The Metropolitan Museum of Art 17.21.47, public domain.
- `nocturne-thun.jpg`: Nocturne, Lake of Thun. Joseph Mallord William Turner, Lake of Thun, from the Liber Studiorum, etching and mezzotint, 1808. The Metropolitan Museum of Art 17.21.60, public domain.
- `nocturne-pond.jpg`: Nocturne, A Pond with a Fisherman. Adolphe Appian, A Pond with a Fisherman along the River Ain, charcoal, 1868 to 1870. The Metropolitan Museum of Art 1998.359, public domain.
- `nocturne-sunset.jpg`: Nocturne, Sunset. Maxime Lalanne, Sunset, etching, 1882. The Metropolitan Museum of Art 1987.1182.10, public domain.
- `star-chart.svg`: the plain fallback without a picture, cream lines and a disc. Own drawing. Colours are fixed in the file; `Kit.wallpaper()` gives the version that follows the tokens.

Treatment of a plate: cut to 16:9 so the picture fills the screen and its edge never shows, greyed a little and darkened to one depth, so glass and text read alike on all of them. A tonal print (lithotint, aquatint, mezzotint) carries the grain of its paper and stone, which reads as noise on a screen: `smooth` in albums.json takes it out with an edge-keeping filter and keeps the forms. An etching of lines has no `smooth`, as its lines are the picture. A plate may bring a second picture for the light variant (`light`), `<album>-<plate>-light.jpg`; without one it keeps its own.

A new plate or album is an entry in `src/design/albums.json`: `accent` and `second` for the album, and for a plate where it differs, as `#rrggbb` or as OKLCH `[lightness, chroma, hue]`; title, who made it and when, credit with collection, number and licence, the source of the scan and how it is cut. Then `cargo strixui wallpapers <album>`, `cargo strixui build` and `cargo strixui check`. Whether the sun and the moon move in it stands in `src/design/skies.json` (docs/skies.md).
