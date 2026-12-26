//! The colours of a picture. A theme is an album; every plate of it is shown in the album's accent and
//! second, or in its own where it names them (src/design/albums.json). Both are picked by hand, and
//! everything else is made from them here: hover and press, the quiet ground, the text in that colour
//! and the text on it, focus, cursor, selection, the keywords and types of code, the series of a chart.
//!
//! The grounds follow the album and not the plate, so a turn of the plates changes the colour of what
//! is chosen or alive and never the sheet it lies on. Text, line, the status colours, the alert and
//! the light of the hours are the same in every album (src/design/palette.json).
//!
//! It is all done in OKLCH, with the lightness steps of one another, and every pair keeps its contrast
//! in the dark and in the light variant: the maths looks for the nearest colour that does.

use crate::colour::{apart, contrast, luminance, oklch, to_oklch};
use crate::tokens::Palette;
use serde_json::Value;

/// Every colour of a theme by name, the terminal's under `term-`
pub type Tokens = Vec<(String, String)>;

/// The dark variant, almost black, or the light one: the same on warm dark grey
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Variant {
    Dark,
    Light,
}

impl Variant {
    pub const ALL: [Variant; 2] = [Variant::Dark, Variant::Light];

    pub fn id(self) -> &'static str {
        match self {
            Variant::Dark => "dark",
            Variant::Light => "light",
        }
    }
}

/// What is picked by hand
#[derive(Clone, Debug, PartialEq)]
pub struct Look {
    pub accent: String,
    pub second: String,
    /// The hue the grounds are tinted in, in degrees; without one they keep the warm black of the palette
    pub ground: Option<f64>,
}

/// The stronger line sets off a heading, a badge or a tooltip. No control rests on it: fields, buttons
/// and choices are a raised ground with light on the edge, and the ring of a radio button is text-faint
pub const BORDER_STRONG: f64 = 1.65;

/// The colour of an error, and the one it takes where the accent is red as well
const ERROR: &str = "#ff6b78";
const ERROR_BESIDE_RED: &str = "#f8875a";
/// Closer than this in hue, an error would read as the accent
const ERROR_APART: f64 = 30.0;

/// Accent and second closer than this in OKLab are one colour to the eye: two curves would be one
const TWO_COLOURS: f64 = 0.10;
/// Closer than this to the alert, the accent would say that something is wrong
const NOT_ALERT: f64 = 0.07;

/// The colours code can take for strings, numbers and constants, each kind with its own first
const CODE: [(&str, [&str; 4]); 3] = [
    (
        "syntax-string",
        ["#cdb98a", "#a9bd93", "#d9a98c", "#a3bfb8"],
    ),
    (
        "syntax-number",
        ["#d99a6c", "#d59aa6", "#b9bb7e", "#cdb98a"],
    ),
    (
        "syntax-constant",
        ["#c3a6c9", "#d59aa6", "#9db4cf", "#a3bfb8"],
    ),
];
/// Closer than this in hue, two kinds of code look the same
const CODE_APART: f64 = 24.0;

pub fn get<'a>(t: &'a Tokens, name: &str) -> &'a str {
    t.iter()
        .find(|(k, _)| k == name)
        .map(|(_, v)| v.as_str())
        .unwrap_or_else(|| panic!("no token {name}"))
}

pub fn set(t: &mut Tokens, name: &str, v: String) {
    match t.iter_mut().find(|(k, _)| k == name) {
        Some(slot) => slot.1 = v,
        None => t.push((name.to_string(), v)),
    }
}

/// A colour as the design files write it: "#rrggbb", or [lightness, chroma, hue] in OKLCH
pub fn colour(v: &Value) -> String {
    match v {
        Value::String(s) => {
            assert!(
                s.len() == 7 && s.starts_with('#') && s[1..].chars().all(|c| c.is_ascii_hexdigit()),
                "\"{s}\" is no colour: write #rrggbb or [lightness, chroma, hue]"
            );
            s.to_lowercase()
        }
        Value::Array(a) if a.len() == 3 => {
            let n = |i: usize| a[i].as_f64().expect("a number");
            oklch(n(0), n(1), n(2))
        }
        other => panic!("{other} is no colour: write #rrggbb or [lightness, chroma, hue]"),
    }
}

/// The quiet colour across from an accent, for a theme that names no second one
pub fn partner(accent: &str) -> String {
    oklch(0.67, 0.045, (to_oklch(accent).2 + 150.0) % 360.0)
}

/// Every colour of a look
pub fn colours(p: &Palette, look: &Look, variant: Variant) -> Tokens {
    let mut t = p.shared(variant);
    t.extend(p.grounds(variant, look.ground));
    accent(&mut t, &look.accent);
    second(&mut t, &look.second);

    let accent = get(&t, "accent").to_string();
    let (l, c, h) = to_oklch(&accent);
    let raised = get(&t, "surface-raised").to_string();
    set(&mut t, "focus", lighten_to(&raised, 4.0, h, c, l + 0.06));
    set(&mut t, "border-active", accent.clone());
    set(&mut t, "error", error_for(&accent).to_string());

    let (keyword, kind) = (
        get(&t, "accent-text").to_string(),
        get(&t, "second-text").to_string(),
    );
    for (name, value) in code(&keyword, &kind) {
        set(&mut t, name, value);
    }
    // The first two series are the two colours of the picture, the last two the same two much lighter,
    // and a grey stands between them: five steps of lightness, so they hold without colour
    let lighter = |name: &str| {
        let (l, c, h) = to_oklch(get(&t, name));
        oklch(l + 0.14, c * 0.8, h)
    };
    let (chart_4, chart_5) = (lighter("accent"), lighter("second"));
    for (name, value) in [
        ("chart-1", accent.clone()),
        ("chart-2", get(&t, "second").to_string()),
        ("chart-4", chart_4),
        ("chart-5", chart_5),
        ("syntax-keyword", keyword),
        ("syntax-type", kind),
    ] {
        set(&mut t, name, value);
    }

    let deeper = if variant == Variant::Dark { 0.27 } else { 0.33 };
    for (name, value) in [
        ("term-background", get(&t, "background").to_string()),
        ("term-cursor", accent),
        ("term-selection", oklch(deeper, (c * 0.4).min(0.07), h)),
    ] {
        set(&mut t, name, value);
    }
    t
}

/// The accent as a fill with everything that belongs to it: its two steps, its quiet ground, its text
/// and what is written on it
fn accent(t: &mut Tokens, wish: &str) {
    let (l, c, h) = to_oklch(wish);
    let steps = |l: f64| [l, l + 0.04, l - 0.05].map(|l| oklch(l, c, h));
    let grounds = [get(t, "background"), get(t, "surface")].map(String::from);
    let dark = get(t, "surface-sunken").to_string();
    // The nearest lightness at which a label reads on all three steps and the fill stands out from
    // the sheet; white wins where a dark label would be no nearer
    let fits = |label: &str, l: f64| {
        let fills = steps(l);
        fills.iter().all(|f| contrast(label, f) >= 4.5)
            && grounds.iter().all(|g| contrast(&fills[0], g) >= 3.0)
    };
    let nearest = |label: &str| {
        (0..160).find_map(|i| {
            let by = f64::from(i) * 0.005;
            [l - by, l + by]
                .into_iter()
                .find(|l| (0.06..0.95).contains(l) && fits(label, *l))
                .map(|l| (by, l))
        })
    };
    let (label, l) = match (nearest("#ffffff"), nearest(&dark)) {
        (Some((a, l)), Some((b, _))) if a <= b => ("#ffffff".to_string(), l),
        (_, Some((_, l))) => (dark, l),
        (Some((_, l)), None) => ("#ffffff".to_string(), l),
        (None, None) => panic!("no lightness of {wish} carries a label"),
    };
    let [rest, hover, pressed] = steps(l);
    set(t, "accent", rest);
    set(t, "accent-hover", hover);
    set(t, "accent-pressed", pressed);
    set(t, "on-accent", label);
    quiet(t, "accent", l, c, h);
}

/// The second colour: a line and a small fill, 3:1 or more on every ground, with its quiet ground and
/// its text. Nothing is written on it, so it needs no label
fn second(t: &mut Tokens, wish: &str) {
    let (l, c, h) = to_oklch(wish);
    let raised = get(t, "surface-raised").to_string();
    let second = lighten_to(&raised, 3.0, h, c, l);
    let l = to_oklch(&second).0;
    set(t, "second", second);
    quiet(t, "second", l, c, h);
}

/// The quiet ground in the hue of a colour, a step over the sheet, and the colour as text
fn quiet(t: &mut Tokens, name: &str, l: f64, c: f64, h: f64) {
    let step = to_oklch(get(t, "surface-raised")).0 + 0.025;
    set(
        t,
        &format!("{name}-soft"),
        oklch(step, (c * 0.35).min(0.06), h),
    );
    let lightest = lightest(&[
        get(t, "surface-raised"),
        get(t, &format!("{name}-soft")),
        get(t, "background"),
    ]);
    let text = lighten_to(&lightest, 5.0, h, c.min(0.16), l.max(0.70));
    set(t, &format!("{name}-text"), text);
}

/// The colours of strings, numbers and constants beside those of keywords and types: each kind keeps
/// its own unless the picture has taken that hue
fn code(keyword: &str, kind: &str) -> Vec<(&'static str, String)> {
    let mut taken = vec![keyword.to_string(), kind.to_string()];
    CODE.iter()
        .map(|(name, choices)| {
            let free = |c: &&&str| taken.iter().all(|t| hues_apart(c, t) >= CODE_APART);
            let chosen = choices.iter().find(free).unwrap_or(&choices[0]).to_string();
            taken.push(chosen.clone());
            (*name, chosen)
        })
        .collect()
}

/// Degrees between the hues of two colours
fn hues_apart(a: &str, b: &str) -> f64 {
    let d = (to_oklch(a).2 - to_oklch(b).2).abs() % 360.0;
    d.min(360.0 - d)
}

/// The first of the colours with the highest luminance
pub fn lightest(colours: &[&str]) -> String {
    let mut best = colours[0];
    for c in &colours[1..] {
        if luminance(c) > luminance(best) {
            best = c;
        }
    }
    best.to_string()
}

/// Raises L until the colour reaches the contrast minimum on bg
pub fn lighten_to(bg: &str, minimum: f64, h: f64, c: f64, mut l: f64) -> String {
    let mut col = oklch(l, c, h);
    while contrast(&col, bg) < minimum && l < 0.97 {
        l += 0.01;
        col = oklch(l, c, h);
    }
    col
}

/// Red, unless the accent is red too: then vermilion, as long as that lies further from it
fn error_for(accent: &str) -> &'static str {
    let red = hues_apart(accent, ERROR);
    if red < ERROR_APART && hues_apart(accent, ERROR_BESIDE_RED) > red {
        ERROR_BESIDE_RED
    } else {
        ERROR
    }
}

/// The contrast rows of one theme: (foreground, ground, ratio, minimum)
pub fn checks(t: &Tokens) -> Vec<(String, String, f64, f64)> {
    let mut rows = Vec::new();
    let mut need = |fg: &str, grounds: &[&str], min: f64| {
        for b in grounds {
            rows.push((
                fg.to_string(),
                b.to_string(),
                contrast(get(t, fg), get(t, b)),
                min,
            ));
        }
    };
    let sheet = ["background", "surface"];
    let all = ["background", "surface", "surface-raised"];
    for text in [
        "text",
        "text-muted",
        "error",
        "warning",
        "success",
        "info",
        "accent-text",
        "alert-text",
        "second-text",
    ] {
        need(text, &all, 4.5);
    }
    need("text-faint", &sheet, 4.5);
    need("border-strong", &all, BORDER_STRONG);
    need("focus", &all, 3.0);
    need("second", &all, 3.0);
    need("border-active", &["background"], 1.8);
    for name in ["accent", "alert", "second"] {
        need(
            &format!("{name}-text"),
            &[format!("{name}-soft").as_str()],
            4.5,
        );
    }
    for name in ["accent", "alert"] {
        need(name, &sheet, 3.0);
        for step in ["", "-hover", "-pressed"] {
            need(
                &format!("on-{name}"),
                &[format!("{name}{step}").as_str()],
                4.5,
            );
        }
    }
    for kind in [
        "keyword", "string", "number", "function", "type", "constant", "comment", "operator",
    ] {
        need(&format!("syntax-{kind}"), &sheet, 4.5);
    }
    for i in 1..=5 {
        need(&format!("chart-{i}"), &["surface"], 3.0);
    }
    need(
        "term-foreground",
        &["term-background", "term-selection"],
        4.5,
    );
    need("term-cursor", &["term-background"], 3.0);
    for name in crate::targets::TERMINAL {
        // Black is a ground, and the four before it have their own rows
        if !matches!(
            name,
            "background" | "foreground" | "cursor" | "selection" | "black"
        ) {
            need(&format!("term-{name}"), &["term-background"], 4.5);
        }
    }
    rows
}

/// What contrast does not say: that the colours of a look are colours of their own. Each problem in words
pub fn told_apart(t: &Tokens) -> Vec<String> {
    let (accent, second, alert) = (get(t, "accent"), get(t, "second"), get(t, "alert"));
    let mut fails = Vec::new();
    let near = apart(accent, second);
    if near < TWO_COLOURS {
        fails.push(format!(
            "accent {accent} and second {second} are one colour to the eye ({near:.3}, at least {TWO_COLOURS})"
        ));
    }
    let near = apart(accent, alert);
    if near < NOT_ALERT {
        fails.push(format!(
            "accent {accent} looks like the alert {alert} ({near:.3}, at least {NOT_ALERT})"
        ));
    }
    fails
}

#[cfg(test)]
mod tests {
    use super::*;

    fn palette() -> Palette {
        let file = concat!(env!("CARGO_MANIFEST_DIR"), "/../src/design/palette.json");
        Palette::load(&crate::read_json(std::path::Path::new(file)))
    }

    /// Any colour an author can pick comes out readable, in both variants
    #[test]
    fn every_hue_gives_a_theme_that_passes() {
        let p = palette();
        for hue in (0..360).step_by(15) {
            for (l, c) in [(0.45, 0.04), (0.55, 0.11), (0.66, 0.08), (0.78, 0.12)] {
                let accent = oklch(l, c, f64::from(hue));
                let look = Look {
                    second: partner(&accent),
                    ground: Some(f64::from(hue)),
                    accent,
                };
                for v in Variant::ALL {
                    for (fg, bg, r, min) in checks(&colours(&p, &look, v)) {
                        assert!(r >= min, "{look:?} {v:?}: {fg} on {bg} {r:.2} < {min}");
                    }
                }
            }
        }
    }

    #[test]
    fn code_keeps_its_kinds_apart_beside_any_picture() {
        for hue in (0..360).step_by(10) {
            let keyword = oklch(0.75, 0.10, f64::from(hue));
            let kind = oklch(0.75, 0.05, f64::from((hue + 150) % 360));
            let mut seen = vec![keyword.clone(), kind.clone()];
            for (name, c) in code(&keyword, &kind) {
                for other in &seen {
                    assert!(
                        hues_apart(&c, other) >= CODE_APART,
                        "{name} {c} beside {other} at {hue}"
                    );
                }
                seen.push(c);
            }
        }
    }

    #[test]
    fn colours_are_read_as_hex_or_oklch() {
        assert_eq!(colour(&serde_json::json!("#C43A24")), "#c43a24");
        assert_eq!(
            colour(&serde_json::json!([0.6, 0.05, 250])),
            oklch(0.6, 0.05, 250.0)
        );
    }

    #[test]
    fn two_colours_that_look_alike_are_named() {
        let p = palette();
        let look = |accent: &str, second: &str| Look {
            accent: accent.into(),
            second: second.into(),
            ground: None,
        };
        let told = |l: &Look| told_apart(&colours(&p, l, Variant::Dark)).len();
        assert_eq!(told(&look("#7f93a8", "#8296ab")), 1);
        assert_eq!(told(&look("#c43a24", "#8298ab")), 1);
        assert_eq!(told(&look("#b5925a", "#8298ab")), 0);
    }
}
