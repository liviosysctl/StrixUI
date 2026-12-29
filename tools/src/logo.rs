//! The owl of Strix and its signs: takes them from a folder of drawings into src/logo/, and writes from there the
//! data `StrixMark` draws them from and the icon files, in the colours of every album.
//!
//! src/logo/signs.json has one entry for every sign: the five parts every form is made of as SVG paths (absolute,
//! M L H V C Q A Z) in a box of 200 by 200, and what a sign adds to them.

use crate::site::{copy, sorted};
use crate::{Src, read, read_json, write};
use regex::{Captures, Regex};
use serde_json::{Map, Value, json};
use std::path::Path;

/// The two colours of the drawings: that of the page they stand in, and the red of the beak
const INK: &str = "currentColor";
const BEAK: &str = "#c8102e";
/// Every sign for large, middle and small sizes, and to be cut against each other where a picture has to show how far
/// something is: all of it whole, and all of it points
const SIZES: [&str; 5] = ["", "-mid", "-small", "-whole", "-points"];
/// The owl, as its drawings are called there and here
const OWL: [(&str, &str); 6] = [
    ("mark", "strix-owl"),
    ("mark-mid", "strix-owl-mid"),
    ("mark-small", "strix-owl-small"),
    ("mark-whole", "strix-owl-whole"),
    ("mark-points", "strix-owl-points"),
    ("mark-closed", "strix-owl-asleep"),
];
/// Forms among the signs that are the owl with its lids moved, which `StrixMark` does by itself
const LIDS: [&str; 3] = ["owl", "closed", "wide"];
const PARTS: [(&str, &str); 5] = [
    ("L", "left"),
    ("l", "leftPupil"),
    ("R", "right"),
    ("r", "rightPupil"),
    ("B", "beak"),
];

/// The drawings of a folder (signs.json, signs/NAME.svg and mark/) into src/logo/
pub fn take(src: &Src, folder: &Path) {
    let drawn = read_json(&folder.join("signs.json"));
    let long = Regex::new(r"\d+\.\d{3,}").expect("regex");
    let logo = src.root.join("logo");
    let save = |from: &str, to: &str| {
        let svg = read(&folder.join(from));
        let svg = long.replace_all(&svg, |c: &Captures| {
            let v: f64 = c[0].parse().expect("a number");
            format!("{}", (v * 100.0).round() / 100.0)
        });
        // Without a size of their own some programs show them tiny
        let svg = svg.replacen("<svg ", r#"<svg width="1000" height="1000" "#, 1);
        write(&logo.join(to), &svg);
    };
    for (there, here) in OWL {
        save(&format!("mark/{there}.svg"), &format!("{here}.svg"));
    }
    let mut signs = Map::new();
    for (name, sign) in drawn["signs"].as_object().expect("signs") {
        if LIDS.contains(&name.as_str()) {
            continue;
        }
        for size in SIZES {
            let file = format!("signs/{name}{size}.svg");
            save(&file, &file);
        }
        signs.insert(name.clone(), slim(sign));
    }
    let count = signs.len();
    let text = serde_json::to_string_pretty(&Value::Object(signs)).expect("signs as JSON");
    write(&logo.join("signs.json"), &(text + "\n"));
    println!("src/logo: the owl and {count} signs");
}

/// A sign with its exact paths, and without what it does not have
fn slim(sign: &Value) -> Value {
    let mut out = Map::new();
    for (short, name) in PARTS {
        out.insert(name.into(), sign["path"][short].clone());
    }
    let list = |key: &str| sign[key].as_array().filter(|l| !l.is_empty());
    if let Some(lines) = list("lines") {
        let lines = lines
            .iter()
            .map(|l| json!({"d": l["d"], "width": l["width"]}));
        out.insert("lines".into(), lines.collect());
    }
    if let Some(pieces) = list("pieces") {
        out.insert(
            "pieces".into(),
            pieces.iter().map(|p| p["d"].clone()).collect(),
        );
    }
    if let Some(holes) = list("holes") {
        out.insert("holes".into(), Value::Array(holes.clone()));
    }
    for (there, here) in [
        ("holesGrowFrom", "holesFrom"),
        ("roomL", "roomLeft"),
        ("roomB", "roomBeak"),
    ] {
        if let Some(value) = sign.get(there).filter(|v| **v != json!(0)) {
            out.insert(here.into(), value.clone());
        }
    }
    Value::Object(out)
}

/// The signs for `StrixMark`, qml/Strix/signs.js, and the parts of the butler for `StrixButler`, qml/Strix/butlerform.js
pub fn write_data(src: &Src, module: &Path) {
    let signs = read_json(&src.root.join("logo/signs.json"));
    let text = serde_json::to_string_pretty(&signs).expect("signs as JSON");
    write(
        &module.join("signs.js"),
        &format!(
            "// The signs of Strix, written from src/logo/signs.json by `cargo strixui build`\n.pragma library\n\nconst SIGNS = {text}\n"
        ),
    );
    // As it is written there: its points are laid out by the rows of the net
    let form = read(&src.root.join("logo/butler.json"));
    write(
        &module.join("butlerform.js"),
        &format!(
            "// The parts of the butler, written from src/logo/butler.json by `cargo strixui build`: the half on the left of\n// the middle, as he is and as the owl, and his points as [column, row, size, 1 for the accent]\n.pragma library\n\nconst FORM = {}\n",
            form.trim_end()
        ),
    );
}

/// The drawings a preview names as {{mark:strix-owl-mid}} or {{mark:signs/git}}, as elements of the page, so that they
/// take the colours of the theme it shows
pub fn inline(src: &Src, html: &str) -> String {
    let name = Regex::new(r"\{\{mark:([\w/-]+)\}\}").expect("regex");
    let id = Regex::new(r##"(id="|url\(#)"##).expect("regex");
    let mut n = 0;
    name.replace_all(html, |c: &Captures| {
        n += 1;
        let svg = read(&src.root.join(format!("logo/{}.svg", &c[1])));
        id.replace_all(&svg, format!("${{1}}m{n}"))
            .replacen(r#" width="1000" height="1000""#, "", 1)
            .replace(BEAK, "var(--accent)")
            .trim()
            .to_string()
    })
    .into_owned()
}

/// The colours a drawing is given: the name they add to the file, ink and beak
pub struct Look {
    pub name: String,
    pub ink: String,
    pub beak: String,
}

/// The pictures for documents, posters and pages outside the system. The owl as it stands is there in the red of
/// Strix, in the accent of every album and in one colour, that of the page around it. Everything else is there as it
/// is drawn, in the colour of the page and the red, to be coloured by who shows it
pub fn write_pictures(src: &Src, out: &Path, cream: &str, albums: Vec<Look>) {
    let from = src.root.join("logo");
    let mut looks = vec![
        Look {
            name: String::new(),
            ink: cream.into(),
            beak: BEAK.into(),
        },
        Look {
            name: "-plain".into(),
            ink: INK.into(),
            beak: INK.into(),
        },
    ];
    looks.extend(albums);
    let coloured = ["strix-owl", "strix-owl-mid", "strix-owl-small"];
    for stem in coloured {
        let owl = read(&from.join(format!("{stem}.svg")));
        for look in &looks {
            write(
                &out.join(format!("{stem}{}.svg", look.name)),
                &owl.replace(BEAK, &look.beak).replace(INK, &look.ink),
            );
        }
    }
    for f in sorted(&from) {
        let picture = f.ends_with(".svg") || f.ends_with(".png");
        if picture && !coloured.contains(&f.trim_end_matches(".svg")) {
            copy(&from.join(&f), &out.join(&f));
        }
    }
    for f in sorted(&from.join("signs")) {
        copy(&from.join("signs").join(&f), &out.join("signs").join(&f));
    }
}
