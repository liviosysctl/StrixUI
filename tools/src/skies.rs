//! The skies of the plates: for every plate whether the sun and the moon can move in it, where its
//! horizon lies, and the two pictures the light of the hour is drawn with (docs/skies.md).

use crate::{Src, read, read_json, site, write};
use serde_json::{Map, Value, json};
use std::path::Path;

/// The two pictures of a sky
const PICTURES: [&str; 2] = ["ink.jpg", "mask.png"];
/// The keys of src/design/skies.json that the shell reads; the others say how the mask is made
const SHOWN: [&str; 6] = ["sky", "horizon", "rise", "shore", "sun", "moon"];

/// Writes assets/Skies/: an entry in the index for every plate of `files`, and the pictures of
/// those that have a sky
pub fn build(src: &Src, out: &Path, files: &[String]) {
    let skies = read_json(&src.root.join("design/skies.json"));
    let dir = out.join("assets/Skies");
    let mut index = Map::new();
    for file in files {
        let name = file.trim_end_matches(".jpg");
        let entry = &skies[name];
        if entry["sky"] != true {
            index.insert(name.into(), json!({ "sky": false }));
            continue;
        }
        let shown: Map<String, Value> = SHOWN
            .iter()
            .map(|k| ((*k).into(), entry[*k].clone()))
            .collect();
        index.insert(name.into(), Value::Object(shown));
        for f in PICTURES {
            let path = Path::new(name).join(f);
            site::copy(&src.root.join("skies").join(&path), &dir.join(&path));
        }
    }
    write(
        &dir.join("index.json"),
        &(serde_json::to_string_pretty(&index).expect("the skies as JSON") + "\n"),
    );
    write(
        &dir.join("README.md"),
        &read(&src.root.join("docs/skies.md")),
    );
}
