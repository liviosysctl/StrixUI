//! The design system as files: tokens, fonts, plates, the component bundle with its previews and
//! READMEs, the docs, and a local preview under build/preview/.

use crate::albums::{Album, Albums, Plate};
use crate::themes::{self, Variant, get};
use crate::{Src, py, read, read_json, targets, tokens, write};
use regex::Regex;
use serde_json::{Map, Value, json};
use std::fs;
use std::path::Path;

/// One component or screen: its card and the files of src/components/<name>/
pub struct Card {
    pub name: String,
    pub screen: bool,
    pub group: String,
    pub height: i64,
    pub width: Option<i64>,
    pub html: String,
    pub doc: String,
    pub css: String,
    pub js: String,
}

pub fn cards(src: &Src, fills: &[(&str, String)]) -> Vec<Card> {
    let index = read_json(&src.root.join("components/index.json"));
    index
        .as_array()
        .expect("index")
        .iter()
        .map(|e| {
            let name = e["name"].as_str().expect("name").to_string();
            let dir = src.root.join("components").join(&name);
            let opt = |f: &str| fs::read_to_string(dir.join(f)).unwrap_or_default();
            let mut js = opt("script.js");
            for (key, value) in fills {
                js = js.replace(key, value);
            }
            Card {
                screen: e["kind"] == "screen",
                group: e["group"].as_str().expect("group").into(),
                height: e["height"].as_i64().expect("height"),
                width: e.get("width").and_then(Value::as_i64),
                html: read(&dir.join("preview.html")),
                doc: read(&dir.join("README.md")),
                css: opt("style.css"),
                js,
                name,
            }
        })
        .collect()
}

/// The star-chart drawing: a few fine cream arcs, one graduated circle, a meridian, one flat disc
pub fn star_chart(colours: Option<&themes::Tokens>, stars: &Value) -> String {
    let (w, h) = (2560, 1440);
    // Without colours it is drawn in those of the page it stands in
    let colour =
        |name: &str| colours.map_or_else(|| format!("var(--{name})"), |t| get(t, name).to_string());
    let (line, acc, bg) = (colour("line"), colour("accent"), colour("background"));
    let st = |col: &str, extra: &str| format!("style=\"stroke:{col};fill:none;{extra}\"");
    let (cx, cy) = (1560.0_f64, 1010.0_f64);
    let mut p = vec![
        format!(
            "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 {w} {h}\" preserveAspectRatio=\"xMidYMid slice\">"
        ),
        format!("<rect width=\"{w}\" height=\"{h}\" style=\"fill:{bg}\"/>"),
    ];
    let (dx, dy, dr) = (1560_i64, 660_i64, 250_i64);
    p.push(format!(
        "<circle cx=\"{dx}\" cy=\"{dy}\" r=\"{dr}\" style=\"fill:{acc}\"/>"
    ));
    for (r, o, wd) in [
        (430, "0.55", "1.5"),
        (640, "0.5", "1.5"),
        (900, "0.42", "1.5"),
        (1210, "0.34", "1.5"),
        (1560, "0.26", "1.5"),
    ] {
        p.push(format!(
            "<circle cx=\"{cx}\" cy=\"{cy}\" r=\"{r}\" {}/>",
            st(&line, &format!("stroke-width:{wd};opacity:{o}"))
        ));
    }
    let (r1, r2) = (640.0_f64, 664.0_f64);
    p.push(format!(
        "<circle cx=\"{cx}\" cy=\"{cy}\" r=\"{r2}\" {}/>",
        st(&line, "stroke-width:1.5;opacity:0.5")
    ));
    let mut ticks = String::new();
    for i in 0..180 {
        let a = f64::from(i * 2).to_radians();
        let ra = r1 - if i % 5 == 0 { 16.0 } else { 0.0 };
        ticks.push_str(&format!(
            "M{:.1} {:.1}L{:.1} {:.1}",
            cx + ra * a.cos(),
            cy + ra * a.sin(),
            cx + r2 * a.cos(),
            cy + r2 * a.sin()
        ));
    }
    p.push(format!(
        "<path d=\"{ticks}\" {}/>",
        st(&line, "stroke-width:1.5;opacity:0.4")
    ));
    p.push(format!(
        "<ellipse cx=\"{cx}\" cy=\"{cy}\" rx=\"1210\" ry=\"360\" transform=\"rotate(-23.4 {cx} {cy})\" {}/>",
        st(&line, "stroke-width:1.5;opacity:0.5")
    ));
    p.push(format!(
        "<path d=\"M{cx} -40L{cx} {}\" {}/>",
        h + 40,
        st(&line, "stroke-width:1.5;opacity:0.4")
    ));
    p.push(format!(
        "<path d=\"M-40 {cy}L{} {cy}\" {}/>",
        w + 40,
        st(&line, "stroke-width:1.5;opacity:0.3")
    ));
    let mut path = String::new();
    for s in stars.as_array().expect("stars") {
        let n = |i: usize| s[i].as_i64().expect("int");
        let (x, y, size) = (n(0), n(1), n(2));
        if (x - dx).pow(2) + (y - dy).pow(2) < (dr + 60).pow(2) {
            continue;
        }
        path.push_str(&format!(
            "M{} {y}h{}M{x} {}v{}",
            x - size,
            2 * size,
            y - size,
            2 * size
        ));
    }
    p.push(format!(
        "<path d=\"{path}\" {}/>",
        st(&line, "stroke-width:1.5;opacity:0.75")
    ));
    p.push("</svg>".into());
    p.concat()
}

/// The Lucide symbols in use: name to the inner markup of its SVG
pub fn icons(src: &Src, names: &Value) -> Vec<(String, String)> {
    let comment = Regex::new(r"(?s)<!--.*?-->").expect("regex");
    let inner = Regex::new(r"(?s)<svg[^>]*>(.*)</svg>").expect("regex");
    let space = Regex::new(r"\s+").expect("regex");
    names
        .as_array()
        .expect("icons")
        .iter()
        .map(|n| {
            let n = n.as_str().expect("name");
            let text = read(&src.root.join("icons").join(format!("{n}.svg")));
            let text = comment.replace_all(&text, "");
            let body = inner.captures(&text).expect("an svg")[1].to_string();
            (
                n.to_string(),
                space.replace_all(&body, " ").trim().to_string(),
            )
        })
        .collect()
}

/// The red the eyes of the owl are drawn in, in src/logo/
const OWL_EYES: &str = "#c8102e";

/// The name of a plate as a theme of the previews (`data-theme`)
fn theme_id(album: &Album, plate: &Plate) -> String {
    format!("{}-{}", album.id, plate.id)
}

/// The pictures, their skies, the albums as data, the star chart and the owl
fn assets(src: &Src, out: &Path, albums: &Albums, palette: &tokens::Palette, stars: &Value) {
    let walls = out.join("assets/Wallpapers");
    let mut files: Vec<String> = albums.plates().flat_map(|(_, p)| p.files()).collect();
    files.sort();
    for f in &files {
        copy(&src.root.join("wallpapers").join(f), &walls.join(f));
    }
    // Every plate of the folder has its entry among the skies
    crate::skies::build(src, out, &files);
    let colours = albums.default().colours(palette, Variant::Dark);
    write(
        &walls.join("star-chart.svg"),
        &star_chart(Some(&colours), stars),
    );
    // The albums as data, for whoever turns the plates: the theme engine of the distribution
    let list: Vec<Value> = albums
        .albums
        .iter()
        .map(|a| {
            let plates: Vec<Value> = a
                .plates
                .iter()
                .map(|p| {
                    let t = themes::colours(palette, &p.look, Variant::Dark);
                    json!({
                        "id": p.id, "title": p.title, "short": p.short, "credit": p.credit,
                        "accent": get(&t, "accent"), "second": get(&t, "second"),
                        "file": p.file, "light": p.light, "lens": p.lens, "glow": p.glow,
                    })
                })
                .collect();
            json!({
                "id": a.id, "name": a.name, "description": a.description,
                "accent": a.accent, "second": a.second, "plates": plates,
            })
        })
        .collect();
    write(
        &out.join("albums.json"),
        &(serde_json::to_string_pretty(&list).expect("albums as JSON") + "\n"),
    );
    // the owl, for documents, posters and pages outside the system, and one per album, the drawing and
    // the reduced one for small sizes: the eyes in the accent of the theme
    let logo = out.join("assets/Logo");
    for f in sorted(&src.root.join("logo")) {
        copy(&src.root.join("logo").join(&f), &logo.join(&f));
    }
    for stem in ["strix-owl", "strix-owl-small"] {
        let owl = read(&src.root.join("logo").join(format!("{stem}.svg")));
        for a in &albums.albums {
            let t = a.colours(palette, Variant::Dark);
            write(
                &logo.join(format!("{stem}-{}.svg", a.id)),
                &owl.replace(OWL_EYES, get(&t, "accent")),
            );
        }
    }
}

pub fn build(src: &Src, out: &Path, albums: &Albums, palette: &tokens::Palette) {
    if out.exists() {
        fs::remove_dir_all(out).expect("remove the old output");
    }
    let design = read_json(&src.root.join("design/tokens.json"));
    let meta = read_json(&src.root.join("design/build.json"));
    let hotkeys = read_json(&src.root.join("design/hotkeys.json"));
    let title = meta["title"].as_str().expect("title");

    let t = tokens::tokens(&design, palette, albums);
    write(&out.join("tokens.json"), &(py::json(&t, Some(1)) + "\n"));
    for f in sorted(&src.root.join("fonts")) {
        let shipped = meta["fonts"]
            .as_array()
            .expect("fonts")
            .iter()
            .any(|n| *n == f.as_str());
        if shipped || f.starts_with("LICENSE") {
            copy(
                &src.root.join("fonts").join(&f),
                &out.join("fonts").join(&f),
            );
        }
    }
    assets(src, out, albums, palette, &meta["stars"]);

    // the values the previews take from the albums and the hotkeys
    let first = albums.default();
    let shown: Vec<Value> = first
        .plates
        .iter()
        .map(|p| {
            let t = themes::colours(palette, &p.look, Variant::Dark);
            json!({
                "id": theme_id(first, p), "name": p.title, "short": p.short,
                "wall": format!("../../assets/Wallpapers/{}", p.file), "accent": get(&t, "accent"),
            })
        })
        .collect();
    let hk: Vec<Value> = hotkeys
        .as_array()
        .expect("hotkeys")
        .iter()
        .enumerate()
        .map(|(i, h)| json!({"g": h["group"], "t": h["action"], "k": h["keys"], "w": h["target"], "id": i}))
        .collect();
    let fills = [
        ("{{PLATES}}", py::json_ascii(&Value::Array(shown))),
        ("{{HOTKEYS}}", py::json_ascii(&Value::Array(hk))),
    ];
    let all = cards(src, &fills);

    // bundle
    let names: Vec<Value> = all
        .iter()
        .filter(|c| !c.screen)
        .map(|c| json!({"name": c.name}))
        .collect();
    let header = format!(
        "/* @ds-bundle: {} */\n",
        py::json_ascii(&json!({"format": 4, "namespace": meta["namespace"], "components": names}))
    );
    let icon_list = icons(src, &meta["icons"]);
    let mut icon_map = Map::new();
    for (n, s) in &icon_list {
        icon_map.insert(n.clone(), Value::String(s.clone()));
    }
    let plates: Vec<Value> = albums
        .plates()
        .map(|(a, p)| {
            json!({
                "id": theme_id(a, p), "album": a.id, "name": p.title, "plate": p.caption(),
                "wall": format!("../assets/Wallpapers/{}", p.file),
                "lens": [p.lens[0], p.lens[1]],
            })
        })
        .collect();
    let js = read(&src.root.join("bundle.js"))
        .replace("__ICONS__", &py::json(&Value::Object(icon_map), None))
        .replace(
            "__WALL__",
            &py::json_ascii(&Value::String(star_chart(None, &meta["stars"]))),
        )
        .replace("__PLATES__", &py::json(&Value::Array(plates), None));
    assert!(!js.contains("</script") && !js.contains("<!--"));
    write(&out.join("components/bundle.js"), &(header + &js));
    write(
        &out.join("components/bundle.css"),
        &read(&src.root.join("bundle.css")),
    );
    write(
        &out.join("components/index.d.ts"),
        &read(&src.root.join("components/index.d.ts")),
    );

    let usage = read_json(&src.root.join("docs/usage.json"));
    for c in &all {
        let mut attrs = format!("group=\"{}\" height={}", c.group, c.height);
        if let Some(w) = c.width {
            attrs.push_str(&format!(" width={w}"));
        }
        let style = if c.css.is_empty() {
            String::new()
        } else {
            format!("<style>\n{}\n</style>", c.css.trim())
        };
        let html = format!(
            "<!-- @dsCard {attrs} -->\n<!doctype html>\n<html lang=\"en\">\n<head><meta charset=\"utf-8\"><title>{} — preview</title>{style}</head>\n<body>\n{}\n<script>\nKit.hydrate(document);\n{}\n</script>\n</body>\n</html>\n",
            c.name,
            c.html.trim(),
            c.js.trim()
        );
        assert!(html.len() < 256_000);
        write(
            &out.join(format!("components/{}/preview.html", c.name)),
            &html,
        );
        write(
            &out.join(format!("components/{}/README.md", c.name)),
            &format!(
                "# {}\n\n{}\n{}",
                c.name,
                c.doc.trim(),
                usage_section(&usage, &c.name, c.screen)
            ),
        );
    }
    write(
        &out.join("components/Cover/preview.html"),
        &read(&src.root.join("docs/cover.html")),
    );

    // the README with the colours of the albums, the docs and the list of the plates
    let mut rows = vec![
        "| Album | `accent` | `second` | Pictures |".to_string(),
        "| --- | --- | --- | --- |".to_string(),
    ];
    for a in &albums.albums {
        rows.push(format!(
            "| {} | `{}` | `{}` | {} {} |",
            a.name,
            a.accent,
            a.second,
            a.plates.len(),
            a.description
        ));
    }
    let docs = src.root.join("docs");
    write(
        &out.join("README.md"),
        &read(&docs.join("README.md")).replace("{{ALBUMS}}", &rows.join("\n")),
    );
    for f in ["motion.md", "surfaces.md"] {
        write(&out.join(f), &read(&docs.join(f)));
    }
    let list: Vec<String> = albums
        .plates()
        .map(|(a, p)| {
            let credit = p.credit.trim_end_matches('.');
            format!("- `{}`: {}, {}. {credit}.", p.file, a.name, p.title)
        })
        .collect();
    write(
        &out.join("assets/Wallpapers/README.md"),
        &read(&docs.join("wallpapers.md")).replace("{{PLATES}}", &list.join("\n")),
    );
    write(&out.join("tokens.css"), &tokens::css(&t, title));
    write_preview(src, out, &all, &theme_id(first, &first.plates[0]));
    targets::write_all(&targets::Design {
        src,
        out,
        tokens: &t,
        order: &tokens::order(&design),
        albums,
        palette,
        hotkeys: &hotkeys,
        icons: &icon_list,
    });

    let components = all.iter().filter(|c| !c.screen).count();
    println!(
        "{}: {components} components, {} screens",
        out.strip_prefix(std::env::current_dir().unwrap_or_default())
            .unwrap_or(out)
            .display(),
        all.len() - components
    );
}

fn usage_section(usage: &Value, name: &str, screen: bool) -> String {
    if screen {
        return usage["screens"]
            .get(name)
            .and_then(Value::as_str)
            .map(|t| format!("\n## In Quickshell\n\n{t}\n"))
            .unwrap_or_default();
    }
    let Some(entry) = usage["qml"].get(name) else {
        return String::new();
    };
    let types: Vec<String> = entry[0]
        .as_str()
        .expect("types")
        .split(',')
        .map(|t| format!("`{}`", t.trim()))
        .collect();
    format!(
        "\n## In Quickshell (Linux shell and apps)\n\n`import Strix`, then {}.\n\n```qml\n{}\n```\n\n## In HTML (the previews)\n\n{}\n",
        types.join(", "),
        entry[1].as_str().expect("example"),
        usage["tauri"].as_str().expect("tauri")
    )
}

/// One page per preview with the tokens, the stylesheet and the script loaded, to look at from the disk
fn write_preview(src: &Src, out: &Path, all: &[Card], theme: &str) {
    let preview = src.repo.join("build/preview");
    if preview.exists() {
        fs::remove_dir_all(&preview).expect("remove the old preview");
    }
    fs::create_dir_all(&preview).expect("build/preview");
    let rel = "../../design-system";
    let head = format!(
        "<link rel=\"stylesheet\" href=\"{rel}/tokens.css\"><link rel=\"stylesheet\" href=\"{rel}/components/bundle.css\"><script src=\"{rel}/components/bundle.js\"></script>"
    );
    let mut links = String::new();
    let mut pages: Vec<(&str, &str)> = vec![("Cover", "Overview")];
    pages.extend(all.iter().map(|c| (c.name.as_str(), c.group.as_str())));
    for (name, group) in pages {
        let page = read(&out.join(format!("components/{name}/preview.html")))
            .replace("../../assets/", &format!("{rel}/assets/"))
            .replacen("<head>", &format!("<head>{head}"), 1)
            .replace(
                "<html lang=\"en\">",
                &format!("<html lang=\"en\" data-theme=\"{theme}\">"),
            );
        write(&preview.join(format!("{name}.html")), &page);
        links.push_str(&format!(
            "<li><a href=\"{name}.html\">{name}</a> <small>{group}</small></li>"
        ));
    }
    write(
        &preview.join("index.html"),
        &format!(
            "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><title>Strix previews</title><style>body{{background:#0b0a09;color:#ece6da;font:13px/1.8 monospace;padding:24px}}a{{color:#f2556a}}small{{color:#77726a}}</style></head><body><h1>Strix previews</h1><ul>{links}</ul></body></html>\n"
        ),
    );
}

pub fn copy(from: &Path, to: &Path) {
    if let Some(dir) = to.parent() {
        fs::create_dir_all(dir).expect("a folder");
    }
    fs::copy(from, to).unwrap_or_else(|e| panic!("cannot copy {}: {e}", from.display()));
}

pub fn sorted(dir: &Path) -> Vec<String> {
    let mut names: Vec<String> = fs::read_dir(dir)
        .unwrap_or_else(|e| panic!("cannot read {}: {e}", dir.display()))
        .flatten()
        .map(|e| e.file_name().to_string_lossy().into_owned())
        .collect();
    names.sort();
    names
}
