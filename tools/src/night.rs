//! A picture of the night sky as a plate: it keeps its colours, held down so that glass and light
//! text can lie on it. What was the ink of a sheet becomes nearly black, a glow stays a glow, and
//! nothing is brighter than the text over it.

use crate::wallpapers::{self, Cut, H, W};
use image::imageops::{self, FilterType};
use image::{Rgb, Rgb32FImage, RgbImage};
use serde_json::Value;
use std::path::Path;

/// `night` in albums.json. An album has one for all its plates; what a plate writes itself goes before.
///
/// - `turn`: quarter turns to the right, for a picture that lies on its side in the scan
/// - `beside` [left, right]: how much of the width stays beside a sheet that is upright or has its
///   subject in the middle. It is filled with the plain sky of its edge, and nothing is drawn there
/// - `scan` [black, white]: the greys of the scan, 0 to 1, that become the darkest and the brightest
/// - `gamma`: over 1 darkens what lies between them
/// - `high`: the brightest of the plate, 0 to 1
/// - `colour`: how much of the colour of the scan stays, 1 all of it
/// - `grain`: a fine grain in steps of 255, so that a soft glow shows no bands
pub struct Night {
    pub turn: u64,
    pub beside: [f64; 2],
    pub scan: [f64; 2],
    pub gamma: f64,
    pub high: f64,
    pub colour: f64,
    pub grain: f64,
}

impl Night {
    /// The treatment of a plate: its own values before those of its album; None without either
    pub fn load(album: &Value, plate: &Value) -> Option<Night> {
        if album.is_null() && plate.is_null() {
            return None;
        }
        let of = |key: &str| {
            if plate[key].is_null() {
                &album[key]
            } else {
                &plate[key]
            }
        };
        let one = |key: &str, or: f64| of(key).as_f64().unwrap_or(or);
        let two = |key: &str, or: [f64; 2]| {
            of(key).as_array().map_or(or, |a| {
                assert_eq!(a.len(), 2, "albums.json: night.{key} takes two numbers");
                [0, 1].map(|k| a[k].as_f64().expect("a number"))
            })
        };
        Some(Night {
            turn: of("turn").as_u64().unwrap_or(0) % 4,
            beside: two("beside", [0.0; 2]),
            scan: two("scan", [0.0, 1.0]),
            gamma: one("gamma", 1.0),
            high: one("high", 0.8),
            colour: one("colour", 1.0),
            grain: one("grain", 0.0),
        })
    }
}

/// The darkest of a plate, of 255
const GROUND: f64 = 6.0;
/// Over how many pixels a picture passes into the plain sky beside it
const SEAM: u32 = 140;
/// Keeps the hue of what is nearly black from running wild, of 1
const FLOOR: f64 = 0.02;

/// Prints the scan as a plate of 2560 by 1440
pub fn plate(scan: &Path, cut: &Cut, night: &Night, out: &Path) {
    let img = framed(scan, cut, night);
    let light: Vec<f64> = img.pixels().map(|p| luma(p.0.map(f64::from))).collect();
    let mut channels =
        [0, 1, 2].map(|k| -> Vec<f64> { img.pixels().map(|p| f64::from(p.0[k])).collect() });
    let mut calm = light.clone();
    if cut.smooth > 0.0 {
        let size = [W as usize, H as usize];
        channels = channels.map(|c| wallpapers::guided(&c, &light, size, 4, cut.smooth));
        calm = wallpapers::guided(&light, &light, size, 4, cut.smooth);
    }
    let [black, white] = night.scan;
    let mut noise = Noise(0x5745_1eaf);
    let mut plate = RgbImage::new(W, H);
    for (i, p) in plate.pixels_mut().enumerate() {
        let v = ((calm[i] - black) / (white - black))
            .clamp(0.0, 1.0)
            .powf(night.gamma);
        let grain = noise.next() * night.grain;
        *p = Rgb([0, 1, 2].map(|k| {
            let hue = (channels[k][i].max(0.0) + FLOOR) / (calm[i].max(0.0) + FLOOR);
            let hue = 1.0 + (hue - 1.0) * night.colour;
            let c = (GROUND + (night.high * 255.0 - GROUND) * v) * hue + grain;
            c.round().clamp(0.0, 255.0) as u8
        }));
    }
    // Better than the other plates are kept: a dark glow shows the blocks of a JPEG first
    wallpapers::save_at(&plate, out, 90);
}

fn luma(c: [f64; 3]) -> f64 {
    0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
}

/// The cut of the scan at the size of the screen, in steps finer than those of eight bits, with the
/// plain sky beside it
fn framed(scan: &Path, cut: &Cut, night: &Night) -> Rgb32FImage {
    let sheet = image::open(scan)
        .unwrap_or_else(|e| panic!("cannot read {}: {e}", scan.display()))
        .to_rgb8();
    let sheet = match night.turn {
        1 => imageops::rotate90(&sheet),
        2 => imageops::rotate180(&sheet),
        3 => imageops::rotate270(&sheet),
        _ => sheet,
    };
    let [left, right] = night.beside.map(|b| (b * f64::from(W)).round() as u32);
    let wide = W - left - right;
    let [x, y, w, h] = cut.part(
        [sheet.width(), sheet.height()].map(f64::from),
        f64::from(wide) / f64::from(H),
    );
    let part = imageops::crop_imm(&sheet, x as u32, y as u32, w as u32, h as u32).to_image();
    let part = image::DynamicImage::ImageRgb8(part).into_rgb32f();
    let part = imageops::resize(&part, wide, H, FilterType::Lanczos3);
    if left + right == 0 {
        return part;
    }
    let edges = [
        (left > 0).then(|| edge(&part, 0)),
        (right > 0).then(|| edge(&part, wide - SEAM)),
    ];
    let mut img = Rgb32FImage::new(W, H);
    for (px, py, p) in img.enumerate_pixels_mut() {
        let inside = i64::from(px) - i64::from(left);
        let at = inside.clamp(0, i64::from(wide) - 1) as u32;
        let mut c = part.get_pixel(at, py).0;
        // How far into the picture, from the side that is nearer and has plain sky beside it
        for (sky, depth) in edges.iter().zip([inside, i64::from(wide) - 1 - inside]) {
            if let Some(sky) = sky {
                let t = (depth as f32 / SEAM as f32).clamp(0.0, 1.0);
                let t = t * t * (3.0 - 2.0 * t);
                c = [0, 1, 2].map(|k| sky[k][py as usize] as f32 * (1.0 - t) + c[k] * t);
            }
        }
        *p = Rgb(c);
    }
    img
}

/// The plain sky at an edge of the picture for every line: the mean of what stands there without its
/// stars, calmed along the height
fn edge(part: &Rgb32FImage, from: u32) -> [Vec<f64>; 3] {
    [0, 1, 2].map(|k| {
        let lines: Vec<f64> = (0..H)
            .map(|y| {
                let mut line: Vec<f32> = (from..from + SEAM)
                    .map(|x| part.get_pixel(x, y).0[k])
                    .collect();
                line.sort_by(f32::total_cmp);
                let half = &line[line.len() / 5..line.len() * 3 / 5];
                half.iter().map(|v| f64::from(*v)).sum::<f64>() / half.len() as f64
            })
            .collect();
        wallpapers::window_mean(&lines, 1, H as usize, 50)
    })
}

/// A grain that is the same in every build: the sum of two even numbers of -1 to 1, halved
struct Noise(u32);

impl Noise {
    fn even(&mut self) -> f64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 17;
        self.0 ^= self.0 << 5;
        f64::from(self.0) / f64::from(u32::MAX) * 2.0 - 1.0
    }
    fn next(&mut self) -> f64 {
        (self.even() + self.even()) / 2.0
    }
}
