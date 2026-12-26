// Every token of the Strix design system. {{generated}}
//
// The colours follow the theme engine at runtime: Strix.Shell's ThemeFile reads
// /run/strix/theme/tokens.json and calls apply(). Without it (a gallery, a test) the
// built-in themes below are used, picked by `current`.
pragma Singleton
import QtQuick

QtObject {
    id: theme

    // ------------------------------------------------------------ which theme
    /// Id of the theme in use. Set it to preview a god; apply() sets it from the engine.
    property string current: "{{default}}"
    /// Variant of the theme in use: dark or light. apply() sets it from the engine.
    property string variant: "dark"
    /// Ids in the order of the theme picker, the default first.
    readonly property var order: {{order}}
    /// Name, description, wallpaper file and plate caption of every theme.
    readonly property var gods: ({
{{info}}
    })
    /// Folder of the wallpapers, with a trailing slash. The shell may point it elsewhere.
    property url wallpapers: Qt.resolvedUrl("../../assets/Wallpapers/")
    /// A theme from a connected theme repository: id, name, description, dir (its folder), plate. Set by apply().
    property var external: null
    /// Name, description and plate of the theme in use, built in or external.
    readonly property var about: gods[current] || (external && external.id === current ? external : gods["{{default}}"])
    /// Ids of the albums in the order of the theme picker, the default first.
    readonly property var albumOrder: ownAlbumOrder.concat(moreAlbums.map(a => a.id))
    readonly property var ownAlbumOrder: {{albumOrder}}
    /// Albums the shell adds beside the built-in ones (the themes of theme repositories): each
    /// { id, name, description, plates }, a plate with id, title, short, theme, lens and `address`,
    /// where its own picture is.
    property var moreAlbums: []
    /// Name, description and plates of every album. A plate has id, title, short (who and when),
    /// theme (the colours it is shown in), file, lens (where the lens sits when it follows the
    /// picture, as shares of the width and the height) and light (it has a plate for the light variant).
    readonly property var albums: {
        const all = Object.assign({}, ownAlbums)
        for (const a of moreAlbums) all[a.id] = a
        return all
    }
    readonly property var ownAlbums: ({
{{albums}}
    })
    /// The album and the plate on the desktop. show() sets them; apply() takes them from the engine.
    property string album: "{{album}}"
    property string plate: "{{plate}}"
    /// The plate on the desktop, as the album lists it.
    readonly property var aboutPlate: plateOf(album, plate)
    /// What the plate on the desktop shows and who made it, for a Plate.
    readonly property string plateCaption: {
        if (external && external.id === current) return external.plate
        const x = aboutPlate
        return !x ? "" : gods[x.id] && x.theme === x.id ? gods[x.id].plate : x.title + ". " + x.short
    }
    /// The lens stands where the plate puts it instead of in the middle of the screen.
    property bool lensFollows: false

    function plateOf(a, p) {
        const al = albums[a]
        if (!al) return null
        for (const x of al.plates) if (x.id === p) return x
        return al.plates[0]
    }
    /// The album that holds the plate of the theme `id`: the album of the gods for a god.
    function albumOfTheme(id) {
        for (const a of albumOrder) for (const x of albums[a].plates) if (x.id === id && x.theme === id) return a
        return ""
    }
    /// The file of a plate; the light plate where the plate has one and the variant is light.
    function plateFile(a, p) {
        const x = plateOf(a, p)
        if (x && x.address) return x.address
        if (!x) return wallpapers + gods["{{default}}"].wallpaper
        return wallpapers + (variant === "light" && x.light ? x.file.replace(".jpg", "-light.jpg") : x.file)
    }
    /// Puts a plate of an album on the desktop, in the colours of its theme.
    function show(a, p) {
        const x = plateOf(a, p)
        if (!x) return
        album = a
        plate = x.id
        preview(x.theme)
    }
    /// The wallpaper on the desktop, or the plate of the god or the external theme `id`.
    function wallpaper(id) {
        if (!id) return external && external.id === current ? "file://" + external.dir + "/wallpaper.jpg" : plateFile(album, plate)
        // Every god has two plates: the dark one and, for the light variant, <god>-light.jpg
        if (gods[id]) return wallpapers + (variant === "light" ? gods[id].wallpaper.replace(".jpg", "-light.jpg") : gods[id].wallpaper)
        if (external && external.id === id) return "file://" + external.dir + "/wallpaper.jpg"
        return wallpapers + gods["{{default}}"].wallpaper
    }

    /// Colours read from the engine's tokens.json; empty until apply() ran.
    property var live: null
    property var liveTerminal: null

    /// Takes the engine's tokens.json (already parsed). Unknown or missing colours fall back to the built-in theme.
    function apply(tokens) {
        if (!tokens || !tokens.colors) return
        if (tokens.theme && !themes[tokens.theme])
            external = { id: tokens.theme, name: tokens.name || tokens.theme, description: tokens.description || "", dir: tokens.dir || "", plate: tokens.plate || "", wallpaper: "wallpaper.jpg" }
        if (tokens.theme) current = tokens.theme
        if (tokens.variant) variant = tokens.variant
        // An engine that knows the albums names the plate; one that knows only themes shows the god
        if (tokens.album && albums[tokens.album]) {
            album = tokens.album
            plate = plateOf(album, tokens.plate || "").id
        } else if (albumOfTheme(current)) {
            album = albumOfTheme(current)
            plate = current
        }
        const base = themes[current] || themes["{{default}}"]
        const merged = Object.assign({}, base)
        for (const k in tokens.colors) if (k in base) merged[k] = tokens.colors[k]
        live = merged
        const t = tokens.terminal
        if (t) {
            const term = Object.assign({}, terminals[current] || terminals["{{default}}"])
            for (const k of ["background", "foreground", "cursor", "selection"]) if (t[k]) term[k] = t[k]
            const names = {{palette}}
            if (t.palette) for (let i = 0; i < names.length && i < t.palette.length; i++) term[names[i]] = t.palette[i]
            liveTerminal = term
        }
    }

    /// Back to the built-in theme of `id` (or of `current`).
    function preview(id) {
        live = null
        liveTerminal = null
        if (id) current = id
    }

    /// a mixed with b: t = 0 gives a, t = 1 gives b (CSS color-mix in srgb)
    function mix(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t) }
    /// The colour with another opacity.
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    /// The colour of a floating surface: `c` as far as `glass` lets it cover
    function smoke(c) { return alpha(c, glass) }
    /// A colour of the tokens as QML reads it: CSS writes the opacity last (#rrggbbaa), QML first
    /// (#aarrggbb), so the scrim would turn into a clear blue.
    /// The Stage an item stands on (the surface it moves with), or null
    function stageOf(item) {
        for (let p = item ? item.parent : null; p; p = p.parent) if (p.strixStage === true) return p
        return null
    }
    function css(v) { return typeof v === "string" && v.length === 9 ? "#" + v.slice(7) + v.slice(1, 7) : v }

    readonly property var c: live || themes[current] || themes["{{default}}"]
    readonly property var tc: liveTerminal || terminals[current] || terminals["{{default}}"]

    // ------------------------------------------------------------ colours
{{colours}}

    // terminal
{{term}}

    // ------------------------------------------------------------ sizes in pixels at scale 1
{{dims}}

    // ------------------------------------------------------------ motion
    /// True when the person asked for less motion; every duration but the theme cycle becomes 1 ms.
    property bool reducedMotion: false
    /// Something opened is cut in like an engraving (Engrave), which takes most of a second. Off:
    /// it is there at once and only its Presence moves it, so what a click opens is open
    property bool engraving: false
{{durs}}
    // easing.bezierCurve for Easing.BezierSpline: x1, y1, x2, y2 and the end point
{{eases}}

    // ------------------------------------------------------------ opacity
{{opac}}
    /// The hair line around a floating surface
    readonly property color glassEdge: alpha(text, glassLine)
    /// What lies on a plate, each the text colour at the opacity of its token: a row under the pointer
    /// and the chosen one, what is typed into or pressed, at rest and under the pointer, the line
    /// between two rows
    readonly property color rowOver: alpha(text, layRow)
    readonly property color chosen: alpha(text, layChosen)
    readonly property color fieldGround: alpha(text, layField)
    readonly property color fieldOver: alpha(text, layFieldOver)
    readonly property color rowLine: alpha(text, layLine)

    // ------------------------------------------------------------ the light of the sky
    // One light shines on everything: the sun or the moon of the picture on the desktop (Lit, Phase,
    // Ruler). What is on, chosen or under the hand is lit by it. It is tinted by the picture, so an
    // evening in the mountains glows differently from a night at sea; "wrong" is always `alert`.
    /// Where they stand: { sun: { x, y, alt }, moon: { x, y, alt, lit } }, x and y as shares of the
    /// picture, alt in degrees over the horizon, lit the share of the moon that shines. The shell
    /// writes it; without it the stars shine.
    property var sky: null
    readonly property real sunAlt: sky ? sky.sun.alt : -30
    /// The sun is so far down that no red is left
    readonly property bool night: sunAlt <= -11
    readonly property bool moonUp: !!sky && sky.moon.alt > 0
    /// Where the light comes from, as a place in the picture: the sun, the red of the evening over the
    /// place where it went down, the moon, or from above
    readonly property point lightAt: {
        if (!sky) return Qt.point(0.3, 0.2)
        if (sunAlt > -1) return Qt.point(sky.sun.x, sky.sun.y)
        if (!night) return Qt.point(Math.min(0.9, Math.max(0.1, sky.sun.x)), 0.6)
        return moonUp ? Qt.point(sky.moon.x, sky.moon.y) : Qt.point(0.62, -0.1)
    }
    readonly property color light: lightOf(sky)
    /// The light under another sky: that of another hour (DayLight)
    function lightOf(at) { return mix(hourLight(at), accentText, lightTint) }
    /// The same before the picture tints it: the sun, the red of the evening, the moon or the stars
    function hourLight(at) {
        const sun = at ? at.sun.alt : -30
        if (sun > 0) return mix(lightLow, lightDay, Math.min(1, sun / 10))
        if (sun > -11) return mix(lightDusk, lightLow, 1 + sun / 11)
        return at && at.moon.alt > 0 ? lightMoon : lightStars
    }
    /// How strong it is, 0 to 1: a thin moon gives less than a full one
    readonly property real lightPower: !night ? 1 : moonUp ? 0.62 + 0.38 * sky.moon.lit : 0.5

    // ------------------------------------------------------------ motion
    // Direct manipulation (motion.md): how far the pointer reaches and what follows it, on the one
    // spring of the system, and the speed of every wave
{{motion}}

    // ------------------------------------------------------------ type
    readonly property string sans: "{{sans}}"
    readonly property string serif: "{{serif}}"
    readonly property string mono: "{{mono}}"
    /// Text styles of the brand book. Label { textStyle: "caption" } applies one.
    readonly property var styles: ({
{{styles}}
    })

    /// The fonts ship with the module, so a gallery or a test needs nothing installed.
    readonly property list<FontLoader> fonts: [
{{fonts}}
    ]

    // ------------------------------------------------------------ the built-in themes
    readonly property var themes: ({
{{themes}}
    })
    readonly property var terminals: ({
{{terms}}
    })
}
