# Wallpapers

The plates of the albums. Nocturne: twelve prints of dusk and weather from the open-access collection of the Metropolitan Museum of Art, public domain, each cut to the screen, greyed a little and darkened to the same depth; they have no light plate. The tonal prints among them (lithotint, aquatint, mezzotint) carry the grain of their paper and stone, which reads as noise on a screen: their `smooth` in albums.json takes it out with an edge-keeping filter and keeps their forms. The etchings of lines have no `smooth`, as their lines are the picture. The gods: Roman gods, each an engraving in neutral ink and paper with one ring in the god's colour on his head. Every god has two plates: `<god>.jpg` for the dark variant and `<god>-light.jpg` for the light one. Seven are one series, the Gods in Niches engraved by Jacob Binck after Giovanni Jacopo Caraglio and Rosso Fiorentino; Janus is not part of that series and keeps his own sheet. Sources: Rijksmuseum, open data, Public Domain Mark. Each file is 2560 by 1440 and made by `cargo strixui wallpapers` from the scan at its full resolution.

- `saturnus.jpg` — Saturnus: accent `#c8102e` on `#080707`. The default desktop. Jacob Binck after Giovanni Jacopo Caraglio after Rosso Fiorentino, Saturnus, from the Gods in Niches, 1530. Rijksmuseum RP-P-1951-178A, public domain.
- `janus.jpg` — Janus: accent `#678d7e` on `#040807`. Janus opens the door of the year, engraved by Robert van Audenaerd after Carlo Maratta, 1685 to 1723. Rijksmuseum RP-P-OB-67.432, public domain.
- `apollo.jpg` — Apollo: accent `#b5925a` on `#090704`. Jacob Binck after Giovanni Jacopo Caraglio after Rosso Fiorentino, Apollo, from the Gods in Niches, 1510 to 1569. Rijksmuseum RP-P-H-H-91, public domain.
- `mars.jpg` — Mars: accent `#9f5836` on `#0b0605`. Jacob Binck after Giovanni Jacopo Caraglio after Rosso Fiorentino, Mars, from the Gods in Niches, 1530. Rijksmuseum RP-P-1951-178I, public domain.
- `vulcanus.jpg` — Vulcanus: accent `#85895b` on `#070804`. Jacob Binck after Giovanni Jacopo Caraglio after Rosso Fiorentino, Vulcanus, from the Gods in Niches, 1530. Rijksmuseum RP-P-1951-178S, public domain.
- `neptunus.jpg` — Neptunus: accent `#546d85` on `#05080b`. Jacob Binck after Giovanni Jacopo Caraglio after Rosso Fiorentino, Neptunus, from the Gods in Niches, 1530. Rijksmuseum RP-P-1951-178E, public domain.
- `pluto.jpg` — Pluto: accent `#746388` on `#08060a`. Jacob Binck after Giovanni Jacopo Caraglio after Rosso Fiorentino, Pluto, from the Gods in Niches, 1530. Rijksmuseum RP-P-1951-178G, public domain.
- `bacchus.jpg` — Bacchus: accent `#93535e` on `#0b0607`. Jacob Binck after Giovanni Jacopo Caraglio after Rosso Fiorentino, Bacchus, from the Gods in Niches, 1530. Rijksmuseum RP-P-1951-178Q, public domain.
- `nocturne-battersea.jpg` — Nocturne, Nocturne. James McNeill Whistler, Nocturne: The Thames at Battersea, lithotint, 1878. The Metropolitan Museum of Art 17.3.159, public domain.
- `nocturne-trees.jpg` — Nocturne, The Three Trees. Rembrandt van Rijn, The Three Trees, etching, engraving and drypoint, 1643. The Metropolitan Museum of Art 29.107.31, public domain.
- `nocturne-venice.jpg` — Nocturne, Nocturne, Venice. James McNeill Whistler, Nocturne, etching and drypoint, 1879 to 1880. The Metropolitan Museum of Art 17.3.86, public domain.
- `nocturne-limehouse.jpg` — Nocturne, Limehouse. James McNeill Whistler, Limehouse, lithotint, 1878. The Metropolitan Museum of Art 17.3.158, public domain.
- `nocturne-tower.jpg` — Nocturne, The Lonely Tower. Samuel Palmer, The Lonely Tower, etching, 1879. The Metropolitan Museum of Art 1986.1232.2, public domain.
- `nocturne-weymouth.jpg` — Nocturne, Weymouth Bay. David Lucas after John Constable, Weymouth Bay, mezzotint, 1830. The Metropolitan Museum of Art 27.4.27, public domain.
- `nocturne-evening.jpg` — Nocturne, Summer Evening. David Lucas after John Constable, Summer Evening, mezzotint, 1829. The Metropolitan Museum of Art 38.23.4, public domain.
- `nocturne-spring.jpg` — Nocturne, Spring. David Lucas after John Constable, Spring, mezzotint, 1829. The Metropolitan Museum of Art 26.67.2, public domain.
- `nocturne-ploughman.jpg` — Nocturne, The Early Ploughman. Samuel Palmer, The Early Ploughman, etching, begun before 1861. The Metropolitan Museum of Art 17.21.47, public domain.
- `nocturne-thun.jpg` — Nocturne, Lake of Thun. Joseph Mallord William Turner, Lake of Thun, from the Liber Studiorum, etching and mezzotint, 1808. The Metropolitan Museum of Art 17.21.60, public domain.
- `nocturne-pond.jpg` — Nocturne, A Pond with a Fisherman. Adolphe Appian, A Pond with a Fisherman along the River Ain, charcoal, 1868 to 1870. The Metropolitan Museum of Art 1998.359, public domain.
- `nocturne-sunset.jpg` — Nocturne, Sunset. Maxime Lalanne, Sunset, etching, 1882. The Metropolitan Museum of Art 1987.1182.10, public domain.
- `star-chart.svg` — the plain fallback without a picture: cream lines and the disc. Own drawing. Colours are fixed in the file; `Kit.wallpaper()` gives the version that follows the tokens.

Treatment of a plate: crop at 16:9 so the sheet fills the screen and its edge never shows; ink is near black and paper a neutral grey, so the only colour is the theme's. Dark: the plate is almost black, with a neutral glow around a fine ring in the `accent` on the head. Light: the plate is lit from the middle and falls off to black at the edges, and the paper inside the ring takes the `accent`. No grain, no second crop pasted in: the ring is a lens over the one picture.

Add further gods only from collections that state public-domain status, give each a theme in `src/design/gods.json` and a plate in `src/design/plates.json`, treat it the same way, and list title, engraver, date, source and licence here.
