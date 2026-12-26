# WindowFrame

How a window looks. Under Hyprland the compositor draws it: 1px border in the colour of the frame, 18px corners, `shadow-window`, 8px (`space-2`) between windows and to the screen edge. The focused window has the light on its edge, all others a grey one, and they are a touch dimmer. The border eases over `dur-slow`; focus never flashes.

- Tiled windows have no title bar. The border colour fades over `dur-base` when focus moves.
- Apps that draw their own frame (outside Hyprland, in the previews) use `k-titlebar`: the name of the app, a muted subtitle, then minimise, maximise, close as targets of 42px; close fills with the accent on hover.
- Click a window in the preview to move focus.

## In Quickshell (Linux shell and apps)

`import Strix`, then `WindowFrame`.

```qml
WindowFrame { title: "Store"; subtitle: "Apps from nixpkgs"; active: true; Label { text: "Zen is installed." } }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
