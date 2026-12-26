// Every token of the Strix design system. {{generated}}
//
// The colours follow the theme engine at runtime: Strix.Shell's ThemeFile reads
// /run/strix/theme/tokens.json and calls apply(). Without it (a gallery, a test) the
// built-in colours below are used, picked by `album`, `plate` and `variant`.
pragma Singleton
import QtQuick

QtObject {
    id: theme

    // ------------------------------------------------------------ which theme
    // A theme is an album: a set of plates in one accent and one second colour, and a plate may have
    // its own two. show() puts a plate on the desktop, apply() takes what the engine wrote.
    /// Id of the theme in use: an album, or a theme of a connected theme repository.
    property string current: "{{album}}"
    /// Variant of the theme in use: dark or light.
    property string variant: "dark"
    /// The album and the plate on the desktop.
    property string album: "{{album}}"
    property string plate: "{{plate}}"
    /// A theme from a theme repository: id, name, description, dir (its folder), caption. Set by apply().
    property var external: null
    /// Name and description of the theme in use.
    readonly property var about: external && external.id === current ? external : albums[current] || albums["{{album}}"]

    /// Ids of the albums in the order of the theme picker, the default first.
    readonly property var albumOrder: ownAlbumOrder.concat(moreAlbums.map(a => a.id))
    readonly property var ownAlbumOrder: {{albumOrder}}
    /// Albums the shell adds beside the built-in ones (the themes of theme repositories): each
    /// { id, name, description, plates }, a plate with id, title, short, theme (the one it is shown
    /// in), accent, lens and `address`, where its own picture is.
    property var moreAlbums: []
    /// Name, description and plates of every album. A plate has id, title, short (who and when), its
    /// accent and second, file, lens (where the lens sits when it follows the picture, as shares of
    /// the width and the height), glow (where the light of the picture itself is, in the same shares,
    /// or null) and light (it has a picture for the light variant).
    readonly property var albums: {
        const all = Object.assign({}, ownAlbums)
        for (const a of moreAlbums) all[a.id] = a
        return all
    }
    readonly property var ownAlbums: ({
{{albums}}
    })

    /// The plate on the desktop, as the album lists it.
    readonly property var aboutPlate: plateOf(album, plate)
    /// What the plate on the desktop shows and who made it, for a Plate.
    readonly property string plateCaption: {
        if (external && external.id === current) return external.caption
        return aboutPlate ? aboutPlate.title + ". " + aboutPlate.short : ""
    }
    /// The lens stands where the plate puts it instead of in the middle of the screen.
    property bool lensFollows: false
    /// Folder of the wallpapers, with a trailing slash. The shell may point it elsewhere.
    property url wallpapers: Qt.resolvedUrl("../../assets/Wallpapers/")

    /// A plate of an album; its first one for an id it does not have, null without the album.
    function plateOf(a, p) {
        const al = albums[a]
        if (!al) return null
        for (const x of al.plates) if (x.id === p) return x
        return al.plates[0]
    }
    /// The picture of a plate, for the light variant its light one where it has one.
    function plateFile(a, p) {
        const x = plateOf(a, p) || plateOf("{{album}}", "")
        if (x.address) return x.address
        return wallpapers + (variant === "light" && x.light ? x.file.replace(".jpg", "-light.jpg") : x.file)
    }
    /// The picture on the desktop.
    function wallpaper() {
        return external && external.id === current ? "file://" + external.dir + "/wallpaper.jpg" : plateFile(album, plate)
    }

    /// Puts a plate of an album on the desktop, in its colours.
    function show(a, p) {
        const x = plateOf(a, p)
        if (!x) return
        album = a
        plate = x.id
        current = x.theme || a
        live = null
    }

    /// Names the plate that is on the desktop: the engine's, for a theme from a repository the one
    /// the shell lists for it
    function hang(a, p) {
        for (const more of external ? moreAlbums : []) if (more.plates.some(x => x.id === current)) {
            a = more.id
            p = current
        }
        if (!albums[a]) return
        album = a
        plate = plateOf(a, p).id
    }
    onAlbumsChanged: if (external) hang(album, plate)

    /// Takes the engine's tokens.json (already parsed). Unknown or missing colours fall back to the built-in ones.
    function apply(tokens) {
        if (!tokens || !tokens.colors) return
        if (tokens.variant) variant = tokens.variant
        if (tokens.theme) {
            external = ownAlbums[tokens.theme] ? null : { id: tokens.theme, name: tokens.name || tokens.theme, description: tokens.description || "", dir: tokens.dir || "", caption: tokens.caption || "" }
            current = tokens.theme
        }
        hang(tokens.album || current, tokens.plate || "")
        const next = Object.assign({}, builtIn)
        for (const k in tokens.colors) if (k in next) next[k] = tokens.colors[k]
        const t = tokens.terminal || {}
        for (const k of ["background", "foreground", "cursor", "selection"]) if (t[k]) next["term-" + k] = t[k]
        const names = {{palette}}
        for (let i = 0; i < names.length && i < (t.palette || []).length; i++) next["term-" + names[i]] = t.palette[i]
        live = next
        settled = true
    }

    // ------------------------------------------------------------ the colours in use
    /// Colours by the names of the tokens: what the engine wrote, else the built-in ones of the plate
    property var live: null
    readonly property var builtIn: {
        const of = tables[album] ? album : "{{album}}"
        const table = Object.assign({}, tables[of][variant] || tables[of].dark)
        const look = looks[of + "/" + plate]
        if (look) ofAPlate.forEach((name, i) => table[name] = (look[variant] || look.dark)[i])
        return table
    }
    readonly property var wanted: live || builtIn
    onWantedChanged: turnTo(wanted)

    // A change of plate turns the colours over in the time the picture takes, in a few steps: what
    // follows a colour is drawn anew at every one of them
    /// The colours turned to, and those it turns from
    property var to: null
    property var from: null
    property real turned: 1
    readonly property int turnSteps: 24
    readonly property real turn: Math.round(turned * turnSteps) / turnSteps
    /// The first colours stand at once: false until the engine has said which
    property bool settled: false
    readonly property NumberAnimation turning: NumberAnimation {
        target: theme
        property: "turned"
        from: 0
        to: 1
        duration: theme.durReveal
        easing.type: Easing.InOutQuad
    }

    function turnTo(next) {
        turning.stop()
        if (to && settled && !reducedMotion) {
            const now = {}
            for (const name in next) if (name in to && (to[name] !== next[name] || turned < 1)) now[name] = colour(name)
            from = now
            turned = 0
            to = next
            turning.start()
        } else {
            to = next
            from = null
            turned = 1
        }
    }
    /// A colour of the tokens as it is at this moment of the turn
    function colour(name) {
        const c = Qt.color(css((to || wanted)[name]))
        return turn < 1 && from && from[name] ? mix(from[name], c, turn) : c
    }

    /// a mixed with b: t = 0 gives a, t = 1 gives b (CSS color-mix in srgb)
    function mix(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t) }
    /// The colour with another opacity.
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    /// The colour of a floating surface: `c` as far as `glass` lets it cover
    function smoke(c) { return alpha(c, glass) }
    /// The Stage an item stands on (the surface it moves with), or null
    function stageOf(item) {
        for (let p = item ? item.parent : null; p; p = p.parent) if (p.strixStage === true) return p
        return null
    }
    /// A colour of the tokens as QML reads it: CSS writes the opacity last (#rrggbbaa), QML first
    /// (#aarrggbb), so the scrim would turn into a clear blue.
    function css(v) { return typeof v === "string" && v.length === 9 ? "#" + v.slice(7) + v.slice(1, 7) : v }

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
    /// Where the light comes from, as a place in the picture: the light of the picture itself where it
    /// has one (a comet, an eclipse), else the sun, the red of the evening over the place where it went
    /// down, the moon, or from above
    readonly property point lightAt: {
        const own = external && external.id === current ? null : aboutPlate
        if (own && own.glow) return Qt.point(own.glow[0], own.glow[1])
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

    // ------------------------------------------------------------ the built-in colours
    /// Every album, dark and light, in the colours of its first plate
    readonly property var tables: ({
{{tables}}
    })
    /// The colours that change from plate to plate, and of every plate its own in that order
    readonly property var ofAPlate: {{ofAPlate}}
    readonly property var looks: ({
{{looks}}
    })
}
