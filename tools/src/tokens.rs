//! tokens.json, the one source of every value, and tokens.css made from it.

use crate::albums::Albums;
use crate::colour::{oklch, to_oklch};
use crate::themes::{self, Tokens, Variant};
use serde_json::{Map, Value, json};

/// What is the same in every album (src/design/palette.json): text, line, the status colours, the
/// light of the hours, the alert, the terminal, and the lightness of the grounds
pub struct Palette {
    shared: Map<String, Value>,
    /// What the light variant has of its own among them
    light: Map<String, Value>,
    terminal: Map<String, Value>,
    grounds: Map<String, Value>,
    ground_chroma: Map<String, Value>,
}

fn colours(table: &Map<String, Value>, prefix: &str) -> Tokens {
    table
        .iter()
        .map(|(k, v)| {
            let hex = v.as_str().unwrap_or_else(|| panic!("palette.json: {k}"));
            (format!("{prefix}{k}"), hex.to_string())
        })
        .collect()
}

impl Palette {
    pub fn load(data: &Value) -> Palette {
        let table = |key: &str| {
            data[key]
                .as_object()
                .unwrap_or_else(|| panic!("palette.json: {key} is missing"))
                .clone()
        };
        Palette {
            shared: table("shared"),
            light: table("shared-light"),
            terminal: table("terminal"),
            grounds: table("grounds"),
            ground_chroma: table("ground-chroma"),
        }
    }

    /// The colours that do not follow the album, the terminal's under `term-`
    pub fn shared(&self, variant: Variant) -> Tokens {
        let mut t = colours(&self.shared, "");
        t.extend(colours(&self.terminal, "term-"));
        if variant == Variant::Light {
            for (k, v) in colours(&self.light, "") {
                themes::set(&mut t, &k, v);
            }
        }
        t
    }

    /// The grounds of a variant, as they are or tinted in a hue
    pub fn grounds(&self, variant: Variant, hue: Option<f64>) -> Tokens {
        let steps = self.grounds[variant.id()].as_object().expect("the grounds");
        colours(steps, "")
            .into_iter()
            .map(|(name, hex)| match hue {
                None => (name, hex),
                Some(hue) => {
                    let chroma = self.ground_chroma[&name].as_f64().expect("a chroma");
                    let tinted = oklch(to_oklch(&hex).0, chroma, hue);
                    (name, tinted)
                }
            })
            .collect()
    }
}

pub const ANSI: [&str; 8] = [
    "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white",
];

/// The names of every colour token in the order of tokens.json, the terminal's last
pub fn order(design: &Value) -> Vec<String> {
    let mut names: Vec<String> = design["color"]["order"]
        .as_array()
        .expect("order")
        .iter()
        .map(|n| n.as_str().expect("name").to_string())
        .collect();
    names.extend(["background", "foreground", "cursor", "selection"].map(|n| format!("term-{n}")));
    names.extend(ANSI.map(|a| format!("term-{a}")));
    names.extend(ANSI.map(|a| format!("term-bright-{a}")));
    names
}

/// What a plate has of its own beside the colours of its album: name to value
pub fn own(of_album: &Tokens, of_plate: &Tokens) -> Tokens {
    of_plate
        .iter()
        .filter(|(k, v)| themes::get(of_album, k) != v)
        .cloned()
        .collect()
}

/// The finished tokens.json: static data from src/design/tokens.json, the colours of every album and,
/// under `plates`, what the plates have of their own. A value an album leaves out is that of the first
pub fn tokens(design: &Value, palette: &Palette, albums: &Albums) -> Value {
    let dark: Vec<(&str, Tokens)> = albums
        .albums
        .iter()
        .map(|a| (a.id.as_str(), a.colours(palette, Variant::Dark)))
        .collect();
    let first = &dark[0].1;
    let meta = &design["color"];
    let usage = |name: &str| match name.strip_prefix("term-") {
        None => meta["usage"][name].clone(),
        Some(k) => meta["term_usage"]
            .get(k)
            .cloned()
            .unwrap_or_else(|| Value::String(format!("ANSI {}.", k.replace('-', " ")))),
    };
    let colour_tokens: Vec<Value> = order(design)
        .iter()
        .map(|name| {
            let of_first = themes::get(first, name);
            let value: Map<String, Value> = dark
                .iter()
                .map(|(id, t)| (*id, themes::get(t, name)))
                .filter(|(id, v)| *id == dark[0].0 || *v != of_first)
                .map(|(id, v)| (id.to_string(), Value::String(v.into())))
                .collect();
            json!({"name": name, "value": value, "usage": usage(name)})
        })
        .collect();
    let list: Vec<Value> = albums
        .albums
        .iter()
        .map(|a| json!({"id": a.id, "name": a.name}))
        .collect();
    let plates: Map<String, Value> = albums
        .plates()
        .map(|(a, p)| {
            let of_album = a.colours(palette, Variant::Dark);
            let own: Map<String, Value> =
                own(&of_album, &themes::colours(palette, &p.look, Variant::Dark))
                    .into_iter()
                    .map(|(k, v)| (k, Value::String(v)))
                    .collect();
            (format!("{}-{}", a.id, p.id), Value::Object(own))
        })
        .collect();

    let mut out = Map::new();
    out.insert("name".into(), design["name"].clone());
    out.insert("version".into(), design["version"].clone());
    out.insert(
        "color".into(),
        json!({"themes": list, "plates": plates, "tokens": colour_tokens}),
    );
    for key in [
        "type", "spacing", "radius", "shadow", "line", "size", "duration", "easing", "opacity",
        "motion",
    ] {
        let mut v = design[key].clone();
        if key == "shadow" {
            for s in v["tokens"].as_array_mut().expect("tokens") {
                if let Some(text) = s["value"].as_str() {
                    let filled = text
                        .replace("{background}", themes::get(first, "background"))
                        .replace("{focus}", themes::get(first, "focus"));
                    s["value"] = Value::String(filled);
                }
            }
        }
        out.insert(key.into(), v);
    }
    Value::Object(out)
}

/// The number of a token of the opacity group
pub fn opacity(design: &Value, name: &str) -> f64 {
    design["opacity"]["tokens"]
        .as_array()
        .expect("tokens")
        .iter()
        .find(|t| t["name"] == name)
        .and_then(|t| t["value"].as_str())
        .and_then(|v| v.parse().ok())
        .unwrap_or_else(|| panic!("no opacity {name}"))
}

pub fn css(t: &Value, title: &str) -> String {
    let themes = t["color"]["themes"].as_array().expect("themes");
    let first = themes[0]["id"].as_str().expect("id");
    let colours = t["color"]["tokens"].as_array().expect("tokens");
    let s = |v: &Value| {
        v.as_str()
            .map(str::to_string)
            .unwrap_or_else(|| v.to_string())
    };
    let mut out = vec![
        format!("/* {title} — generated from tokens.json */"),
        format!(":root, [data-theme=\"{first}\"] {{"),
    ];
    for c in colours {
        out.push(format!("  --{}: {};", s(&c["name"]), s(&c["value"][first])));
    }
    for sh in t["shadow"]["tokens"].as_array().expect("shadow") {
        out.push(format!("  --{}: {};", s(&sh["name"]), s(&sh["value"])));
    }
    out.push("}".into());
    for th in &themes[1..] {
        let id = th["id"].as_str().expect("id");
        out.push(format!("[data-theme=\"{id}\"] {{"));
        for c in colours {
            if let Some(v) = c["value"].get(id) {
                out.push(format!("  --{}: {};", s(&c["name"]), s(v)));
            }
        }
        out.push("}".into());
    }
    // One plate of an album: what is its own, over the colours of the album
    let plates = t["color"]["plates"].as_object().expect("plates");
    let varies = |c: &&Value| {
        c["value"].as_object().is_some_and(|v| v.len() > 1)
            || plates.values().any(|own| own.get(s(&c["name"])).is_some())
    };
    let varying: Vec<&Value> = colours.iter().filter(varies).collect();
    for (id, own) in plates {
        let own = own.as_object().expect("colours");
        let album = themes
            .iter()
            .filter_map(|th| th["id"].as_str())
            .find(|a| id.starts_with(&format!("{a}-")))
            .expect("the album of a plate");
        out.push(format!("[data-theme=\"{id}\"] {{"));
        for c in &varying {
            let name = s(&c["name"]);
            let of_album = c["value"].get(album).unwrap_or(&c["value"][first]);
            out.push(format!(
                "  --{name}: {};",
                s(own.get(&name).unwrap_or(of_album))
            ));
        }
        out.push("}".into());
    }
    out.push(":root {".into());
    for fam in [
        "spacing", "radius", "line", "size", "duration", "easing", "opacity", "motion",
    ] {
        for x in t[fam]["tokens"].as_array().expect("tokens") {
            out.push(format!("  --{}: {};", s(&x["name"]), s(&x["value"])));
        }
    }
    for (k, v) in t["type"]["families"].as_object().expect("families") {
        out.push(format!("  --font-{k}: {};", s(v)));
    }
    out.push("}".into());
    for g in t["type"]["groups"].as_array().expect("groups") {
        for st in g["styles"].as_array().expect("styles") {
            out.push(format!(
                ".{} {{ font-family: var(--font-{}); font-size: {}; line-height: {}; font-weight: {};{}{} }}",
                s(&st["name"]),
                s(&g["family"]),
                s(&st["fontSize"]),
                num(&st["lineHeight"]),
                num(&st["fontWeight"]),
                st.get("fontStyle").map(|v| format!(" font-style: {};", s(v))).unwrap_or_default(),
                st.get("letterSpacing").map(|v| format!(" letter-spacing: {};", s(v))).unwrap_or_default(),
            ));
        }
    }
    for f in t["type"]["fonts"].as_array().expect("fonts") {
        out.push(format!(
            "@font-face {{ font-family: \"{}\"; src: url(\"{}\") format(\"woff2\"); font-weight: {}; font-style: {}; font-display: block; }}",
            s(&f["family"]),
            s(&f["file"]),
            s(&f["weight"]),
            s(&f["style"])
        ));
    }
    out.join("\n") + "\n"
}

/// A value as Python's '%s' writes it: strings bare, numbers as repr
pub fn num(v: &Value) -> String {
    match v {
        Value::String(s) => s.clone(),
        Value::Number(n) if n.is_f64() => crate::py::repr(n.as_f64().expect("f64")),
        other => other.to_string(),
    }
}
