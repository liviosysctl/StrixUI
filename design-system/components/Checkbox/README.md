# Checkbox

A choice that is confirmed later, with the form's button. Several may be on at once.

- Markup: `<label class="k-check"><input type="checkbox"><span></span>Label</label>`.
- The mark is a ring that fills with the light like the moon; a tick stands on it (`Phase` in QML).

## In Quickshell (Linux shell and apps)

`import Strix`, then `CheckBox`.

```qml
CheckBox { text: "Wi-Fi"; checked: true }
```

## In HTML (the previews)

The markup of the preview with `tokens.css`, `components/bundle.css` and `components/bundle.js`; call `Kit.hydrate(root)` after adding it.
