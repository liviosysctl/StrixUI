//! strixui pack REPO [--check]: builds a theme repository, themes outside the albums with the same
//! colour rules, each with an engraving.
//!
//! A theme repository (layout 1, see the README of strix-theme-template) holds strix-themes.toml and
//! themes/<id>/ with theme.toml (theme engine format 1), wallpaper.jpg and wallpaper.toml. Its
//! source.toml is the recipe:
//!
//!     [[theme]]
//!     id = "lantern"
//!     name = "Lantern"
//!     description = "One line about the colour."
//!     accent = [0.55, 0.10, 32]            # OKLCH lightness, chroma, hue; or "#rrggbb"
//!     accent2 = [0.74, 0.10, 85]           # optional second colour (second and its family) and that of discs2
//!     [theme.plate]
//!     source = "rijks:Tgakd:3200"          # rijks:<Micrio id>:<width>, aic:<IIIF id>, or file:<path in the repository>
//!     crop = [0.05, 0.42, 0.95]            # x0, y0, x1 of the scan; the height follows from 16:9
//!     # or, for a scene taller than 16:9, set it whole on a ground of ink instead of crop:
//!     # fit = [0.04, 0.03, 0.95, 0.86]     # x0, y0, x1, y1 of the scan
//!     # place = [1500, 0.96]               # centre x on the 2560 by 1440 picture, height as a share of 1440
//!     disc = [1330, 520, 260]              # centre and radius of the accent disc on the 2560 by 1440 picture
//!     discs2 = [[900, 300, 120]]           # optional, with accent2: discs in the second colour
//!     caption = "What it shows and who made it."
//!     credit = "Maker, title, date. Collection, number, licence"
//!     licence = "public domain"            # public domain or CC0 only

use crate::colour::{oklch, to_oklch};
use crate::targets;
use crate::themes::{self, Look, Variant, get};
use crate::tokens::{self, Palette};
use crate::wallpapers::{self, Disc, Mode, Print};
use crate::{Src, check, py, read, read_json, write};
use regex::Regex;
use serde_json::Value;
use std::path::Path;
use toml::Value as Toml;

const LICENCES: [&str; 2] = ["public domain", "CC0"];

fn num(v: &Toml) -> f64 {
    v.as_float()
        .or_else(|| v.as_integer().map(|i| i as f64))
        .expect("a number")
}

fn nums(v: &Toml) -> Vec<f64> {
    v.as_array()
        .expect("a list of numbers")
        .iter()
        .map(num)
        .collect()
}

fn text<'a>(v: &'a Toml, key: &str) -> &'a str {
    v.get(key)
        .and_then(Toml::as_str)
        .unwrap_or_else(|| panic!("{key} is missing"))
}

fn colour(v: &Toml) -> String {
    match v.as_str() {
        Some(hex) => hex.to_string(),
        None => {
            let n = nums(v);
            oklch(n[0], n[1], n[2])
        }
    }
}

/// The colours a recipe picks. One without a second colour gets the quiet one across from its accent
fn look(spec: &Toml) -> Look {
    let accent = colour(&spec["accent"]);
    Look {
        second: spec
            .get("accent2")
            .map_or_else(|| themes::partner(&accent), colour),
        ground: Some(to_oklch(&accent).2),
        accent,
    }
}

pub fn wallpaper_toml(caption: &str, credit: &str, licence: &str) -> String {
    let q = |s: &str| py::json_ascii(&Value::String(s.into()));
    format!(
        "caption = {}\ncredit = {}\nlicence = {}\n",
        q(caption),
        q(credit),
        q(licence)
    )
}

pub fn build(src: &Src, palette: &Palette, repo: &Path, only_check: bool) -> bool {
    let source: Toml =
        toml::from_str(&read(&repo.join("source.toml"))).expect("source.toml is not TOML");
    let order = tokens::order(&read_json(&src.root.join("design/tokens.json")));
    let id_re = Regex::new(r"^[a-z][a-z0-9]*(-[a-z0-9]+)*$").expect("regex");
    let cache = src.repo.join("build/engravings");
    let mut fails = Vec::new();
    let empty = Vec::new();
    for spec in source
        .get("theme")
        .and_then(Toml::as_array)
        .unwrap_or(&empty)
    {
        let id = text(spec, "id");
        if !id_re.is_match(id) || id.len() > 32 {
            fails.push(format!(
                "{id}: the id must be lowercase letters, digits and single hyphens"
            ));
        }
        let plate = &spec["plate"];
        let licence = plate.get("licence").and_then(Toml::as_str).unwrap_or("");
        if !LICENCES.contains(&licence) {
            fails.push(format!("{id}: the picture must be public domain or CC0"));
        }
        let look = look(spec);
        let variants = Variant::ALL.map(|v| (v, themes::colours(palette, &look, v)));
        for (variant, t) in &variants {
            for (fg, bg, r, min) in themes::checks(t).iter().filter(|(_, _, r, min)| r < min) {
                let (variant, min) = (variant.id(), check::min(*min));
                fails.push(format!("{id}, {variant}: {fg} on {bg} {r:.2} < {min}"));
            }
        }
        let dark = &variants[0].1;
        if only_check {
            continue;
        }
        let d = repo.join("themes").join(id);
        let theme = targets::ThemeToml {
            name: text(spec, "name"),
            description: text(spec, "description"),
            made: "Made with strixui pack from source.toml. Change source.toml and build again.",
            variants: &variants,
            plates: &[],
        };
        write(&d.join("theme.toml"), &theme.text(&order));
        write(
            &d.join("wallpaper.toml"),
            &wallpaper_toml(text(plate, "caption"), text(plate, "credit"), licence),
        );
        let mut scan = wallpapers::fetch(&cache, repo, text(plate, "source"));
        if let Some(fit) = plate.get("fit") {
            let f = nums(fit);
            let place = plate
                .get("place")
                .map(nums)
                .unwrap_or_else(|| vec![1280.0, 0.96]);
            scan = wallpapers::fitted(
                &scan,
                [f[0], f[1], f[2], f[3]],
                [place[0], place[1]],
                &cache,
            );
        }
        let more = plate
            .get("discs2")
            .and_then(Toml::as_array)
            .unwrap_or(&empty)
            .iter()
            .map(|x| {
                let n = nums(x);
                let disc = Disc {
                    x: n[0],
                    y: n[1],
                    r: n[2],
                };
                (disc, get(dark, "second").to_string())
            })
            .collect();
        let crop = plate
            .get("crop")
            .map(nums)
            .unwrap_or_else(|| vec![0.0, 0.0, 1.0]);
        let disc = nums(&plate["disc"]);
        let print = Print {
            accent: get(dark, "accent"),
            more,
        };
        wallpapers::make(
            &scan,
            [crop[0], crop[1], crop[2]],
            Disc {
                x: disc[0],
                y: disc[1],
                r: disc[2],
            },
            &print,
            Mode::Dark,
            &d.join("wallpaper.jpg"),
        );
        println!(
            "{id}  accent {} on {}",
            get(dark, "accent"),
            get(dark, "background")
        );
    }
    for f in &fails {
        println!("FAIL {f}");
    }
    println!("FAILS {}", fails.len());
    fails.is_empty()
}
