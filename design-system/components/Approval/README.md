# Approval

Something waits for your yes: a deploy, a merge, a cleanup that an automation or an agent wants to do.

- Markup: `<article class="k-approval" data-state="pending" data-seconds="300" data-expired="…">` with a `header` (who asks, the time left in `time`), an `h3` with what will happen, a `p` with what follows from it, and a `footer` with the buttons and an empty `output`.
- The title names the action; the primary button repeats its verb ("Deploy", "Merge", "Delete"), the other one is "Decline". Each button carries `data-decide` (`approved`, `denied`) and `data-outcome`, the sentence shown afterwards.
- The time left runs down as a line in the accent along the lower edge. When it ends, the approval turns `expired` and nothing happens.
- After a decision the buttons give way to the outcome with its symbol; the card stays as a record. Kit sends `k-decide`.
- Who asks is a Person; what it touches is a Reference. A request that destroys something says so in the `p`.
- Not for: a question in a window (Dialog), a message that needs no answer (Notification).

## In Quickshell (Linux shell and apps)

`import Strix`, then `Approval`.

```qml
Approval {
    asker: "GLaDOS"; bot: true; seconds: 300; verb: "Deploy"
    title: "Deploy Forgejo 13.0.2 to git-01"; text: "The instance restarts; pushes wait for about 20 seconds."
    outcomes: ({ approved: "Deployed.", denied: "Declined. Nothing changed.", expired: "Expired. Nothing changed." })
    onDecided: (answer) => backend.answer(request, answer)
}
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
