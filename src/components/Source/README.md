Where the data of a view comes from and how fresh it is.

- Markup: `<span class="k-source">` with a mark `i`, the service in `b` and the time in `time`.
- States: live (the mark breathes, the text says "live"), `data-state="stale"` (a ring, "as of 11:32"), `data-state="offline"` (warning, "unreachable, as of 11:32").
- One per view, under its title. Where a view shows data of several services, each panel carries its own.
- Not for: the state of a server or a job (Badge, words in a row).
