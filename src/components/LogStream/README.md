Lines from programs as they come: the journal of a host, the console of a server, the logs of a service.

- Markup: `<section class="k-log">` with a `header` (what it shows, a filter field), `.k-log-lines` with one `.k-line` per line, and a `.k-btn` that brings you back to the newest line.
- A line: `time`, the source in `b`, the level as a word in `em`, the text in `span`. Only `warning` and `error` carry a colour (`data-level`); everything else stays quiet, so the one that matters stands out.
- It follows the newest line while you are at the bottom. Scrolled back, it holds still and the button appears. `Kit.log(el).add({ time, host, level, text })` appends; the filter marks what it finds and hides the rest.
- A line that leads somewhere (a ticket, a host) may be chosen: `aria-selected` raises it with the accent line.
- Not for: a terminal you type into (Terminal), the history of one thing told in sentences (Timeline).
