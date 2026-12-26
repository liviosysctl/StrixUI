//! The skies of the plates: for every plate whether the sun and the moon can move in it, where its
//! horizon lies, and the two pictures the light of the hour is drawn with (docs/skies.md).

use crate::wallpapers::{self, H, W};
use crate::{Src, albums::Albums, read, read_json, site, write};
use image::codecs::jpeg::JpegEncoder;
use image::codecs::png::{CompressionType, FilterType, PngEncoder};
use image::{ExtendedColorType, ImageEncoder};
use serde_json::{Map, Value, json};
use std::fs::{self, File};
use std::io::BufWriter;
use std::path::Path;

/// The two pictures of a sky
const PICTURES: [&str; 2] = ["ink.jpg", "mask.png"];
/// The keys of src/design/skies.json that the shell reads; the others say how the pictures are made
const SHOWN: [&str; 9] = [
    "sky", "horizon", "rise", "shore", "disc", "left", "right", "gaps", "mist",
];
const SIZE: [usize; 2] = [W as usize, H as usize];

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
            .filter_map(|k| Some(((*k).into(), entry.get(*k)?.clone())))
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

/// strixui skies [plate ...]: remakes the pictures in src/skies/ of these plates, or of all with a
/// recipe in skies.json, from the scan the plate itself is cut from
pub fn remake(src: &Src, albums: &Albums, names: &[String]) {
    let skies = read_json(&src.root.join("design/skies.json"));
    let cache = src.repo.join("build/engravings");
    for n in names {
        assert!(skies[n]["mask"].is_array(), "{n} has no mask in skies.json");
    }
    for (_, plate) in albums.made() {
        let name = plate.file.trim_end_matches(".jpg");
        let sky = &skies[name];
        let Some(steps) = sky["mask"].as_array() else {
            continue;
        };
        if !(names.is_empty() || names.iter().any(|n| n == name)) {
            continue;
        }
        let (source, cut) = plate.source.as_ref().expect("a source");
        let scan = wallpapers::fetch(&cache, &src.repo, source);
        let mut grey = wallpapers::grey(&scan, cut);
        if let Some(eps) = sky["calm"].as_f64() {
            grey = wallpapers::guided(&grey, &grey, SIZE, 4, eps);
        }
        let colour = sky["colour"].as_f64().unwrap_or(0.0);
        let mut hue = (colour > 0.0).then(|| wallpapers::hue(&scan, cut));
        if let Some(margin) = sky["margin"].as_array() {
            let [left, right] = [0, 1].map(|k| margin[k].as_u64().expect("a margin") as usize);
            cut_margins(&mut grey, left, right);
            for channel in hue.iter_mut().flatten() {
                cut_margins(channel, left, right);
            }
        }
        let [black, white, gamma] = wallpapers::three(&sky["ink"]);
        let ink: Vec<f64> = grey
            .iter()
            .map(|v| {
                ((v - black) / (white - black))
                    .clamp(0.0, 1.0)
                    .powf(1.0 / gamma)
            })
            .collect();
        let mask = mask(&ink, steps);
        let dir = src.root.join("skies").join(name);
        fs::create_dir_all(&dir).expect("the folder of the sky");
        let [ink_to, mask_to] = PICTURES.map(|f| dir.join(f));
        match &hue {
            Some(hue) => save_tinted(&ink, hue, colour, &ink_to),
            None => save_ink(&ink, &ink_to),
        }
        save_mask(&mask, &mask_to);
        let size = |p: &Path| fs::metadata(p).map(|m| m.len() / 1024).unwrap_or(0);
        println!(
            "{name}  ink {} KiB, mask {} KiB",
            size(&ink_to),
            size(&mask_to)
        );
    }
}

/// Pushes the first `left` and the last `right` pixels of every line, where the edge of the sheet
/// shows, out of the picture, and stretches what stands beside them by a tenth to take their place
fn cut_margins(grey: &mut [f64], left: usize, right: usize) {
    for line in grey.as_chunks_mut::<{ SIZE[0] }>().0 {
        stretch(line, right);
        line.reverse();
        stretch(line, left);
        line.reverse();
    }
}

/// Ends the line `by` pixels earlier, its last part drawn out to the same length
fn stretch(line: &mut [f64], by: usize) {
    let part = 10 * by;
    let from = line.len() - 1 - part;
    let old = line[from..].to_vec();
    for i in 1..=part {
        let at = i as f64 * 0.9;
        let (k, t) = (at as usize, at.fract());
        line[from + i] = old[k] + (old[k + 1] - old[k]) * t;
    }
}

/// How much stands before the sky at every point, 0 to 1. The steps build on each other:
///
/// - `solid`: this outline is all before the sky
/// - `dark` [a, b]: what is darker than `a` stands before it, what is lighter than `b` does not;
///   `in` an outline, `blur` pixels wide, no more than `cover`, and with `joined` only what hangs
///   together with the steps before
/// - `line` [a, b]: the same for thin things before a sky of many tones (masts, twigs): what is
///   darker by `b` than its surroundings `around` pixels wide stands before it, by `a` does not
/// - `open`: this outline is all sky
/// - `snap`: the edges so far move to the edges of the drawing within so many pixels
///
/// `soft` is the width of the edge of an outline. All in pixels of the plate.
fn mask(ink: &[f64], steps: &[Value]) -> Vec<f64> {
    let mut mask: Vec<f64> = vec![0.0; ink.len()];
    let number = |v: &Value, or: f64| v.as_f64().unwrap_or(or);
    for step in steps {
        let soft = number(&step["soft"], 3.0);
        if step["solid"].is_array() {
            let inside = outline(&step["solid"], soft);
            mask.iter_mut()
                .zip(&inside)
                .for_each(|(m, i)| *m = m.max(*i));
        } else if step["open"].is_array() {
            let inside = outline(&step["open"], soft);
            mask.iter_mut()
                .zip(&inside)
                .for_each(|(m, i)| *m *= 1.0 - i);
        } else if let Some(r) = step["snap"].as_f64() {
            let eps = number(&step["eps"], 0.0004);
            let guide = blurred(ink, number(&step["blur"], 1.0));
            mask = wallpapers::guided(&mask, &guide, SIZE, r as usize, eps)
                .iter()
                .map(|v| rise(0.12, 0.88, *v))
                .collect();
        } else {
            let cover = number(&step["cover"], 1.0);
            let inside = outline(&step["in"], soft);
            let mut found = blurred(ink, number(&step["blur"], 0.0));
            if let Some(line) = step["line"].as_array() {
                let [a, b] = [0, 1].map(|k| number(&line[k], 0.0));
                let around = blurred(ink, number(&step["around"], 24.0));
                found
                    .iter_mut()
                    .zip(&around)
                    .for_each(|(v, m)| *v = rise(a, b, m - *v));
            } else {
                let [dark, light] = [0, 1].map(|k| number(&step["dark"][k], 0.0));
                found
                    .iter_mut()
                    .for_each(|v| *v = 1.0 - rise(dark, light, *v));
            }
            found
                .iter_mut()
                .zip(&inside)
                .for_each(|(v, i)| *v *= i * cover);
            if step["joined"] == true {
                keep_joined(&mut found, &mask, 0.35 * cover);
            }
            mask.iter_mut()
                .zip(&found)
                .for_each(|(m, f)| *m = m.max(*f));
        }
    }
    mask
}

/// 0 up to `a`, 1 from `b` on, and a soft way between them
fn rise(a: f64, b: f64, v: f64) -> f64 {
    let t = ((v - a) / (b - a)).clamp(0.0, 1.0);
    t * t * (3.0 - 2.0 * t)
}

/// 1 inside a closed outline of points, 0 outside, with an edge `soft` pixels wide
fn outline(points: &Value, soft: f64) -> Vec<f64> {
    let points: Vec<[f64; 2]> = points
        .as_array()
        .expect("an outline")
        .iter()
        .map(|p| [0, 1].map(|k| p[k].as_f64().expect("a point")))
        .collect();
    let [w, h] = SIZE;
    let mut inside = vec![0.0; w * h];
    for y in 0..h {
        let line = y as f64 + 0.5;
        let mut cuts: Vec<f64> = points
            .iter()
            .zip(points.iter().cycle().skip(1))
            .filter(|(a, b)| (a[1] > line) != (b[1] > line))
            .map(|(a, b)| a[0] + (line - a[1]) / (b[1] - a[1]) * (b[0] - a[0]))
            .collect();
        cuts.sort_by(f64::total_cmp);
        for [from, to] in cuts.as_chunks::<2>().0 {
            let [from, to] = [from, to].map(|x| x.round().clamp(0.0, w as f64) as usize);
            inside[y * w + from..y * w + to].fill(1.0);
        }
    }
    blurred(&inside, soft)
}

/// Three means over a window of `r` pixels, close to a Gaussian of that width
fn blurred(v: &[f64], r: f64) -> Vec<f64> {
    let r = r.round() as usize;
    if r == 0 {
        return v.to_vec();
    }
    (0..3).fold(v.to_vec(), |v, _| {
        wallpapers::window_mean(&v, W as usize, H as usize, r)
    })
}

/// Takes away what is not connected with `ground` through points of more than `least`
fn keep_joined(found: &mut [f64], ground: &[f64], least: f64) {
    let [w, h] = SIZE;
    let mut kept = vec![false; w * h];
    let mut next: Vec<usize> = (0..w * h).filter(|i| ground[*i] > 0.5).collect();
    next.iter().for_each(|i| kept[*i] = true);
    while let Some(i) = next.pop() {
        let (x, y) = (i % w, i / w);
        for ny in y.saturating_sub(1)..(y + 2).min(h) {
            for nx in x.saturating_sub(1)..(x + 2).min(w) {
                let n = ny * w + nx;
                if !kept[n] && found[n] > least {
                    kept[n] = true;
                    next.push(n);
                }
            }
        }
    }
    let kept: Vec<f64> = kept.iter().map(|k| f64::from(u8::from(*k))).collect();
    // A little wider than the part itself, so its soft edge stays
    let near = blurred(&kept, 1.0);
    found
        .iter_mut()
        .zip(near)
        .for_each(|(f, n)| *f *= (n * 4.0).min(1.0));
}

fn file(path: &Path) -> BufWriter<File> {
    BufWriter::new(
        File::create(path).unwrap_or_else(|e| panic!("cannot write {}: {e}", path.display())),
    )
}

fn save_ink(ink: &[f64], out: &Path) {
    let bytes: Vec<u8> = ink.iter().map(|v| (v * 255.0).round() as u8).collect();
    JpegEncoder::new_with_quality(file(out), 76)
        .encode(&bytes, W, H, ExtendedColorType::L8)
        .expect("the ink as a JPEG");
}

/// The ink in the colours of the picture, `colour` of them: every point keeps the brightness of its
/// ink. A colour that would be brighter than paper pales until it fits
fn save_tinted(ink: &[f64], hue: &[Vec<f64>; 3], colour: f64, out: &Path) {
    let mut bytes = Vec::with_capacity(ink.len() * 3);
    for (i, v) in ink.iter().enumerate() {
        let away = [0, 1, 2].map(|k| v * (hue[k][i] - 1.0) * colour);
        let most = away.iter().copied().fold(0.0, f64::max);
        let fits = if v + most > 1.0 {
            (1.0 - v) / most
        } else {
            1.0
        };
        bytes.extend(away.map(|a| ((v + a * fits) * 255.0).round().clamp(0.0, 255.0) as u8));
    }
    JpegEncoder::new_with_quality(file(out), 82)
        .encode(&bytes, W, H, ExtendedColorType::Rgb8)
        .expect("the ink as a JPEG");
}

/// The mask at half the size: it is soft anyway
fn save_mask(mask: &[f64], out: &Path) {
    let [w, h] = SIZE;
    let mut bytes = Vec::with_capacity(w * h / 4);
    for y in (0..h).step_by(2) {
        for x in (0..w).step_by(2) {
            let i = y * w + x;
            let v = (mask[i] + mask[i + 1] + mask[i + w] + mask[i + w + 1]) / 4.0;
            // Nearly nothing is nothing, nearly all is all
            bytes.push((v.mul_add(1.04, -0.02) * 255.0).round().clamp(0.0, 255.0) as u8);
        }
    }
    PngEncoder::new_with_quality(file(out), CompressionType::Best, FilterType::Adaptive)
        .write_image(&bytes, W / 2, H / 2, ExtendedColorType::L8)
        .expect("the mask as a PNG");
}
