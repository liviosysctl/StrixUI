//! The albums of the theme picker. An album is a set of plates; each plate is a wallpaper and names
//! the colour theme it is shown in. The gods are one album: one plate per god, each in his colours.

use crate::gods::Gods;
use crate::night::Night;
use crate::wallpapers::{Cut, H, W};
use serde_json::Value;

pub struct Plate {
    pub id: String,
    pub title: String,
    /// Who made it and when, as short as the picker shows it
    pub short: String,
    pub credit: String,
    /// The colour theme the plate is shown in: the id of a god
    pub theme: String,
    /// File in `assets/Wallpapers/`
    pub file: String,
    /// Where the lens sits when it follows the picture, as shares of the width and the height
    pub lens: [f64; 2],
    /// Where the scan comes from and how it is cut; the plates of the gods are made on their own
    pub source: Option<(String, Cut)>,
}

pub struct Album {
    pub id: String,
    pub name: String,
    pub description: String,
    pub plates: Vec<Plate>,
}

pub struct Albums {
    pub albums: Vec<Album>,
}

fn s(v: &Value, key: &str) -> String {
    v[key]
        .as_str()
        .unwrap_or_else(|| panic!("albums.json: {key} is missing"))
        .to_string()
}

fn numbers<const N: usize>(v: &Value, key: &str) -> [f64; N] {
    let a = v[key]
        .as_array()
        .unwrap_or_else(|| panic!("albums.json: {key} is missing"));
    assert_eq!(a.len(), N, "albums.json: {key} takes {N} numbers");
    std::array::from_fn(|i| a[i].as_f64().expect("a number"))
}

impl Albums {
    /// The albums in the order of the picker, the default first
    pub fn load(data: &Value, gods: &Gods, god_plates: &Value) -> Albums {
        let default = s(data, "default");
        let mut albums: Vec<Album> = data["albums"]
            .as_array()
            .expect("albums")
            .iter()
            .map(|a| {
                let id = s(a, "id");
                let plates = if a["gods"].as_bool() == Some(true) {
                    gods.gods
                        .iter()
                        .map(|g| {
                            let p = &god_plates[&g.id];
                            let [x, y, _] = crate::wallpapers::three(&p["disc"]);
                            Plate {
                                id: g.id.clone(),
                                title: g.name.clone(),
                                short: s(p, "short"),
                                credit: s(p, "credit"),
                                theme: g.id.clone(),
                                file: format!("{}.jpg", g.id),
                                lens: [x / f64::from(W), y / f64::from(H)],
                                source: None,
                            }
                        })
                        .collect()
                } else {
                    let theme = s(a, "theme");
                    assert!(
                        gods.gods.iter().any(|g| g.id == theme),
                        "albums.json: {id} names the theme {theme}, which is no god"
                    );
                    a["plates"]
                        .as_array()
                        .expect("plates")
                        .iter()
                        .map(|p| {
                            let pid = s(p, "id");
                            Plate {
                                file: format!("{id}-{pid}.jpg"),
                                id: pid,
                                title: s(p, "title"),
                                short: s(p, "short"),
                                credit: s(p, "credit"),
                                theme: theme.clone(),
                                lens: numbers(p, "lens"),
                                source: Some((
                                    s(p, "source"),
                                    Cut {
                                        crop: numbers(p, "crop"),
                                        anchor: numbers(p, "anchor"),
                                        grey: p["grey"].as_f64().unwrap_or(0.0),
                                        smooth: p["smooth"].as_f64().unwrap_or(0.0),
                                        night: Night::load(&a["night"], &p["night"]),
                                    },
                                )),
                            }
                        })
                        .collect()
                };
                Album {
                    name: s(a, "name"),
                    description: s(a, "description"),
                    id,
                    plates,
                }
            })
            .collect();
        let first = albums
            .iter()
            .position(|a| a.id == default)
            .unwrap_or_else(|| panic!("albums.json: the default album {default} is not listed"));
        albums.swap(0, first);
        for a in &albums {
            assert!(!a.plates.is_empty(), "albums.json: {} has no plate", a.id);
        }
        Albums { albums }
    }

    /// Every plate that is made from a scan of its own, with the id of its album
    pub fn made(&self) -> impl Iterator<Item = (&Album, &Plate)> {
        self.albums
            .iter()
            .flat_map(|a| a.plates.iter().map(move |p| (a, p)))
            .filter(|(_, p)| p.source.is_some())
    }
}
