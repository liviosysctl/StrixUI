//! strixui check: the contrast of every colour pair of every plate of every album, in the dark and in
//! the light variant, and that its colours are told apart.

use crate::albums::Albums;
use crate::colour::{contrast, mix};
use crate::themes::{self, Tokens, Variant, get};
use crate::tokens::Palette;

const LIGHTS: [&str; 5] = [
    "light-day",
    "light-low",
    "light-dusk",
    "light-moon",
    "light-stars",
];

/// A minimum as short as it is written: 3, 4.5
pub fn min(x: f64) -> String {
    if x.fract() == 0.0 {
        format!("{x:.0}")
    } else {
        format!("{x}")
    }
}

/// The light of every hour as the picture tints it, and `glow`, the plate of what is chosen, further into its
/// colour: ink on the grounds, and what is written on it
fn lights(t: &Tokens, tint: f64, glow: f64) -> Vec<(String, String, f64, f64)> {
    let mut rows = Vec::new();
    for name in LIGHTS {
        let light = mix(get(t, name), get(t, "accent-text"), tint);
        for ground in ["background", "surface", "surface-raised"] {
            let r = contrast(&light, get(t, ground));
            rows.push((format!("tinted {name}"), ground.to_string(), r, 4.5));
        }
        let r = contrast(get(t, "on-light"), &light);
        rows.push(("on-light".into(), format!("tinted {name}"), r, 4.5));
        let plate = mix(&light, get(t, "accent-text"), glow);
        let r = contrast(get(t, "on-light"), &plate);
        rows.push(("on-light".into(), format!("glow of {name}"), r, 4.5));
    }
    rows
}

/// Prints a line for every plate and variant and every row that fails; returns the number of failures.
/// `tint` is how far the picture pulls the light of the sky, `glow` how much further that of a chosen plate
pub fn albums(albums: &Albums, p: &Palette, tint: f64, glow: f64) -> usize {
    let mut fails = 0;
    for (album, plate) in albums.plates() {
        for variant in Variant::ALL {
            let t = themes::colours(p, &plate.look, variant);
            let mut rows = themes::checks(&t);
            rows.extend(lights(&t, tint, glow));
            let lowest = rows
                .iter()
                .min_by(|a, b| (a.2 / a.3).total_cmp(&(b.2 / b.3)))
                .expect("rows");
            println!(
                "{:<26} {:<5} accent {} second {}   {} pairs, the closest {} on {} {:.2} (min {})",
                format!("{}:{}", album.id, plate.id),
                variant.id(),
                get(&t, "accent"),
                get(&t, "second"),
                rows.len(),
                lowest.0,
                lowest.1,
                lowest.2,
                min(lowest.3)
            );
            for (fg, bg, r, m) in rows.iter().filter(|(_, _, r, m)| r < m) {
                fails += 1;
                println!("   FAIL {fg} on {bg} {r:.2} (min {})", min(*m));
            }
            for problem in themes::told_apart(&t) {
                fails += 1;
                println!("   FAIL {problem}");
            }
        }
    }
    println!("FAILS {fails}");
    fails
}
