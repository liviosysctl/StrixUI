//! strixui check: the contrast of every colour pair of the palette and of every god theme.

use crate::colour::{contrast, mix};
use crate::gods::{BORDER_STRONG, Gods, get};
use crate::tokens::Palette;

const LIGHTS: [&str; 5] = [
    "light-day",
    "light-low",
    "light-dusk",
    "light-moon",
    "light-stars",
];

/// A minimum as the old tools printed it: 3, 4.5
fn min(x: f64) -> String {
    if x.fract() == 0.0 {
        format!("{x:.0}")
    } else {
        format!("{x}")
    }
}

/// Prints every row, returns the number of failures
pub fn palette(p: &Palette) -> usize {
    let s = ["background", "surface", "surface-raised"];
    let mut rows: Vec<(String, String, f64, f64)> = Vec::new();
    let mut chk = |fg: &str, bgs: &[&str], m: f64| {
        for b in bgs {
            rows.push((fg.into(), (*b).into(), contrast(&p.c(fg), &p.c(b)), m));
        }
    };
    chk("text", &s, 4.5);
    chk("text-muted", &s, 4.5);
    chk(
        "on-accent",
        &["accent", "accent-hover", "accent-pressed"],
        4.5,
    );
    chk("error", &s, 4.5);
    chk("focus", &s, 3.0);
    chk("accent-text", &s, 4.5);
    chk("warning", &s, 4.5);
    chk("success", &s, 4.5);
    chk("info", &s, 4.5);
    chk("border-strong", &s, BORDER_STRONG);
    chk("text-faint", &s, 4.5);
    chk("accent", &["background", "surface"], 3.0);
    // The light of the sky as ink on a plate, and what is written on it
    for k in LIGHTS {
        chk(k, &s, 4.5);
        chk("on-light", &[k], 4.5);
    }
    let syntax: Vec<String> = p
        .colors
        .keys()
        .filter(|k| k.starts_with("syntax-"))
        .cloned()
        .collect();
    for k in &syntax {
        chk(k, &["background", "surface"], 4.5);
    }
    for k in ["chart-1", "chart-2", "chart-3", "chart-4", "chart-5"] {
        chk(k, &["surface"], 3.0);
    }
    chk("accent-text", &["accent-soft"], 4.5);
    for k in p.terminal.keys() {
        if !matches!(k.as_str(), "background" | "cursor" | "selection" | "black") {
            rows.push((
                format!("term {k}"),
                "term bg".into(),
                contrast(&p.t(k), &p.t("background")),
                4.5,
            ));
        }
    }
    rows.push((
        "term fg".into(),
        "selection".into(),
        contrast(&p.t("foreground"), &p.t("selection")),
        4.5,
    ));
    rows.push((
        "term cursor".into(),
        "term bg".into(),
        contrast(&p.t("cursor"), &p.t("background")),
        3.0,
    ));
    let mut fails = 0;
    for (fg, bg, r, m) in &rows {
        let ok = *r >= *m;
        fails += usize::from(!ok);
        println!(
            "{fg:22} on {bg:16} {r:5.2} (min {}) {}",
            min(*m),
            if ok { "ok" } else { "FAIL" }
        );
    }
    println!("FAILS {fails}");
    fails
}

/// Every theme in both variants; `tint` is how far the picture pulls the light of the sky
pub fn themes(g: &Gods, p: &Palette, tint: f64) -> usize {
    let mut fails = 0;
    for (god, variant) in g
        .gods
        .iter()
        .flat_map(|god| [(god, "dark"), (god, "light")])
    {
        let t = if variant == "dark" {
            g.colours(&god.id)
        } else {
            g.light(&god.id)
        };
        let parts: Vec<String> = t
            .iter()
            .map(|(k, v)| format!("{}={v}", k.replace("accent-", "a-").replace("surface", "s")))
            .collect();
        println!("{:<10} {variant:<5} {}", god.id, parts.join(" "));
        let rows = g.checks(&t);
        for (fg, bg, r, m) in &rows {
            if r < m {
                fails += 1;
                println!("   FAIL {fg:<14} on {bg:<14} {r:.2} (min {})", min(*m));
            }
        }
        for l in LIGHTS {
            let light = mix(&p.c(l), get(&t, "accent-text"), tint);
            let grounds = ["background", "surface", "surface-raised"];
            let worst = grounds
                .iter()
                .map(|b| contrast(&light, get(&t, b)))
                .chain([contrast(&p.c("on-light"), &light)])
                .fold(f64::INFINITY, f64::min);
            if worst < 4.5 {
                fails += 1;
                println!("   FAIL {l} tinted to {light}: {worst:.2} (min 4.5)");
            }
        }
        let lo = rows
            .iter()
            .min_by(|a, b| (a.2 / a.3).total_cmp(&(b.2 / b.3)))
            .expect("rows");
        println!(
            "   lowest margin: {} on {} {:.2} (min {})",
            lo.0,
            lo.1,
            lo.2,
            min(lo.3)
        );
    }
    println!("FAILS {fails}");
    fails
}
