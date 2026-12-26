//! The albums of the theme picker (src/design/albums.json). An album is a set of plates and a theme:
//! an accent, a second colour, and for every plate that differs its own.

use crate::themes::{self, Look, Tokens, Variant};
use crate::tokens::Palette;
use crate::tone::Tone;
use crate::wallpapers::Cut;
use serde_json::Value;

pub struct Plate {
    pub id: String,
    pub title: String,
    /// Who made it and when, as short as the picker shows it
    pub short: String,
    pub credit: String,
    /// The colours the plate is shown in: its own, else those of the album
    pub look: Look,
    /// File in `assets/Wallpapers/`
    pub file: String,
    /// It has a second picture for the light variant, `<album>-<plate>-light.jpg`
    pub light: bool,
    /// Where the lens sits when it follows the picture, as shares of the width and the height
    pub lens: [f64; 2],
    /// Where the light of the picture itself is (a comet, an eclipse, a moon), in the same shares: the
    /// interface is lit from there instead of from the sun and the moon of the hour
    pub glow: Option<[f64; 2]>,
    /// Where the scan comes from
    pub source: String,
    pub cut: Cut,
}

impl Plate {
    /// What a picture is called where there is one line for it
    pub fn caption(&self) -> String {
        format!("{}. {}", self.title, self.short)
    }

    /// Every file of the plate: the picture, and the one for the light variant
    pub fn files(&self) -> Vec<String> {
        let mut files = vec![self.file.clone()];
        if self.light {
            files.push(self.file.replace(".jpg", "-light.jpg"));
        }
        files
    }
}

pub struct Album {
    pub id: String,
    pub name: String,
    pub description: String,
    pub accent: String,
    pub second: String,
    pub plates: Vec<Plate>,
}

impl Album {
    /// The colours of the theme itself: those of the first plate, which stands wherever one picture
    /// stands for the album (the boot, the greeter, the installer)
    pub fn colours(&self, p: &Palette, variant: Variant) -> Tokens {
        themes::colours(p, &self.plates[0].look, variant)
    }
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

fn plate(album: &str, look: &Look, tone: &Value, p: &Value) -> Plate {
    let id = s(p, "id");
    let own =
        |key: &str, of_album: &String| p.get(key).map_or_else(|| of_album.clone(), themes::colour);
    Plate {
        file: format!("{album}-{id}.jpg"),
        title: s(p, "title"),
        short: s(p, "short"),
        credit: s(p, "credit"),
        look: Look {
            accent: own("accent", &look.accent),
            second: own("second", &look.second),
            ground: look.ground,
        },
        light: p["light"].as_bool().unwrap_or(false),
        lens: numbers(p, "lens"),
        glow: p.get("glow").map(|_| numbers(p, "glow")),
        source: s(p, "source"),
        cut: Cut {
            crop: numbers(p, "crop"),
            anchor: numbers(p, "anchor"),
            grey: p["grey"].as_f64().unwrap_or(0.0),
            smooth: p["smooth"].as_f64().unwrap_or(0.0),
            turn: p["turn"].as_u64().unwrap_or(0),
            beside: p.get("beside").map_or([0.0; 2], |_| numbers(p, "beside")),
            mend: p["mend"].as_array().map_or(Vec::new(), |list| {
                list.iter()
                    .map(|m| std::array::from_fn(|i| m[i].as_f64().expect("five numbers")))
                    .collect()
            }),
            tone: Tone::load(tone, &p["tone"]),
        },
        id,
    }
}

fn album(a: &Value) -> Album {
    let id = s(a, "id");
    let colour = |key: &str| {
        themes::colour(
            a.get(key)
                .unwrap_or_else(|| panic!("albums.json: {id} has no {key}")),
        )
    };
    let look = Look {
        accent: colour("accent"),
        second: colour("second"),
        ground: a["ground"].as_f64(),
    };
    let plates: Vec<Plate> = a["plates"]
        .as_array()
        .unwrap_or_else(|| panic!("albums.json: {id} has no plates"))
        .iter()
        .map(|p| plate(&id, &look, &a["tone"], p))
        .collect();
    assert!(!plates.is_empty(), "albums.json: {id} has no plate");
    Album {
        name: s(a, "name"),
        description: s(a, "description"),
        accent: look.accent,
        second: look.second,
        id,
        plates,
    }
}

impl Albums {
    /// The albums in the order of the picker, the default first
    pub fn load(data: &Value) -> Albums {
        let default = s(data, "default");
        let mut albums: Vec<Album> = data["albums"]
            .as_array()
            .expect("albums")
            .iter()
            .map(album)
            .collect();
        let first = albums
            .iter()
            .position(|a| a.id == default)
            .unwrap_or_else(|| panic!("albums.json: the default album {default} is not listed"));
        albums[..=first].rotate_right(1);
        Albums { albums }
    }

    pub fn default(&self) -> &Album {
        &self.albums[0]
    }

    /// Every plate with its album
    pub fn plates(&self) -> impl Iterator<Item = (&Album, &Plate)> {
        self.albums
            .iter()
            .flat_map(|a| a.plates.iter().map(move |p| (a, p)))
    }
}
