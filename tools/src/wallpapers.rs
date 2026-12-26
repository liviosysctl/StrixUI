//! The pictures of the plates, 2560 by 1440.
//!
//! An album's plate (`plate`) is the picture itself: cut to the screen, greyed a little and darkened,
//! so glass and text read alike on all of them. A theme of a theme repository (`make`, for strixui
//! pack) is an engraving in neutral ink and paper whose only colour is the theme's: the dark plate is
//! almost black with a glow around a fine ring in the accent, the light one is lit from the middle and
//! its paper takes the accent inside the ring. The scans come from open-access collections at their
//! full resolution.

use crate::tone::{self, Tone, brightness};
use image::imageops::{self, FilterType};
use image::{GrayImage, Luma, Rgb, RgbImage};
use std::fs;
use std::io::BufWriter;
use std::path::{Path, PathBuf};
use std::process::Command;

pub const W: u32 = 2560;
pub const H: u32 = 1440;
/// Ink, paper and hair line of an engraving
const INK: [f64; 3] = [8.0, 7.0, 7.0];
const PAPER: [f64; 3] = [186.0, 184.0, 178.0];
const LINE: [f64; 3] = [214.0, 208.0, 196.0];

/// A plate source: `file:<path>`, or a scan by its id in the picture service of a collection:
/// `aic` (Art Institute of Chicago), `rijks:<Micrio id>:<width>` (Rijksmuseum), `met:<path>`,
/// `nga` (National Gallery of Art), `cma` (Cleveland, by accession number), `si` (Smithsonian),
/// `getty`, `ycba` (Yale Center for British Art) and `commons:<file name>` (Wikimedia Commons).
/// Where a service scales, the scan comes 3840 or 4000 wide.
pub fn fetch(cache: &Path, base: &Path, source: &str) -> PathBuf {
    let (kind, rest) = source
        .split_once(':')
        .unwrap_or_else(|| panic!("not a plate source: {source}"));
    let (path, url) = match kind {
        "file" => return base.join(rest),
        "aic" => (
            cache.join(format!("{rest}.jpg")),
            format!("https://www.artic.edu/iiif/2/{rest}/full/3000,/0/default.jpg"),
        ),
        "rijks" => {
            let (id, width) = rest.split_once(':').unwrap_or((rest, "3000"));
            (
                cache.join(format!("rijks-{id}.jpg")),
                format!("https://iiif.micr.io/{id}/full/{width},/0/default.jpg"),
            )
        }
        "met" => (
            cache.join(format!("met-{}", rest.replace('/', "-"))),
            format!("https://images.metmuseum.org/CRDImages/{rest}"),
        ),
        "nga" => (
            cache.join(format!("nga-{rest}.jpg")),
            format!("https://api.nga.gov/iiif/{rest}/full/4000,/0/default.jpg"),
        ),
        "cma" => (
            cache.join(format!("cma-{rest}.jpg")),
            format!("https://openaccess-cdn.clevelandart.org/{rest}/{rest}_print.jpg"),
        ),
        "si" => (
            cache.join(format!("si-{rest}.jpg")),
            format!("https://ids.si.edu/ids/deliveryService?id={rest}"),
        ),
        "getty" => (
            cache.join(format!("getty-{rest}.jpg")),
            format!("https://media.getty.edu/iiif/image/{rest}/full/4000,/0/default.jpg"),
        ),
        "ycba" => (
            cache.join(format!("ycba-{rest}.jpg")),
            format!(
                "https://images.collections.yale.edu/iiif/2/ycba:{rest}/full/4000,/0/default.jpg"
            ),
        ),
        "commons" => (
            cache.join(format!("commons-{}.jpg", rest.trim_end_matches(".jpg"))),
            format!("https://commons.wikimedia.org/wiki/Special:FilePath/{rest}?width=3840"),
        ),
        _ => panic!("unknown plate source: {source}"),
    };
    if !path.exists() {
        fs::create_dir_all(cache).expect("the engraving cache");
        let part = path.with_extension("part");
        let ok = Command::new("curl")
            .args([
                "-fsSL",
                "--max-time",
                "300",
                "-A",
                "wallpaper-tool/1.0",
                "-o",
            ])
            .arg(&part)
            .arg(&url)
            .status()
            .map(|s| s.success())
            .unwrap_or(false);
        assert!(ok, "cannot download {url} (curl is needed)");
        fs::rename(&part, &path).expect("the scan");
    }
    path
}

/// A disc of the accent, or of the second colour
pub struct Disc {
    pub x: f64,
    pub y: f64,
    pub r: f64,
}

/// The dark plate or the light one
#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Mode {
    Dark,
    Light,
}

pub struct Print<'a> {
    pub accent: &'a str,
    /// Discs in the second colour of a dual-colour theme
    pub more: Vec<(Disc, String)>,
}

fn rgb(hex: &str) -> [f64; 3] {
    crate::colour::hex2rgb(hex).map(f64::from)
}

/// The crop (x0, y0, x1 of the scan, the height follows from 16:9) at 2560 by 1440, sharpened a little
fn crop(scan: &GrayImage, box_: [f64; 3]) -> GrayImage {
    let (w, h) = (f64::from(scan.width()), f64::from(scan.height()));
    let [x0, y0, x1] = box_;
    let cw = (x1 - x0) * w;
    let ch = cw * f64::from(H) / f64::from(W);
    let (left, top) = ((x0 * w) as i64, (y0 * h) as i64);
    let (right, bottom) = ((x1 * w) as i64, (y0 * h + ch) as i64);
    // Outside the scan is black, as Pillow's crop does it
    let mut part = GrayImage::new((right - left) as u32, (bottom - top) as u32);
    for (x, y, p) in part.enumerate_pixels_mut() {
        let (sx, sy) = (left + i64::from(x), top + i64::from(y));
        if sx >= 0 && sy >= 0 && sx < i64::from(scan.width()) && sy < i64::from(scan.height()) {
            *p = *scan.get_pixel(sx as u32, sy as u32);
        }
    }
    let sized = imageops::resize(&part, W, H, FilterType::Lanczos3);
    // Unsharp mask: radius 2, 60 percent
    let blurred = imageops::blur(&sized, 2.0);
    let mut out = sized.clone();
    for (o, (a, b)) in out.pixels_mut().zip(sized.pixels().zip(blurred.pixels())) {
        let (a, b) = (f64::from(a[0]), f64::from(b[0]));
        *o = Luma([(a + 0.6 * (a - b)).round().clamp(0.0, 255.0) as u8]);
    }
    out
}

/// numpy's percentile with linear interpolation
fn percentile(sorted: &[u8], p: f64) -> f64 {
    let i = p / 100.0 * (sorted.len() - 1) as f64;
    let (lo, hi) = (i.floor() as usize, i.ceil() as usize);
    f64::from(sorted[lo]) + (f64::from(sorted[hi]) - f64::from(sorted[lo])) * (i - lo as f64)
}

/// Grain: a small deterministic generator with Box-Muller, the same picture every build
fn disc_mask(x: f64, y: f64, d: &Disc) -> f64 {
    let dist = ((x - d.x).powi(2) + (y - d.y).powi(2)).sqrt();
    ((d.r - dist) / 1.5 + 0.5).clamp(0.0, 1.0)
}

/// Coverage of a circle line of `width` pixels with radius `r`, at `dist` from the centre
fn ring(dist: f64, r: f64, width: f64) -> f64 {
    (width / 2.0 + 0.5 - (dist - r).abs()).clamp(0.0, 1.0)
}

/// Prints `scan` as a wallpaper of 2560 by 1440 in the colour of one theme
pub fn make(scan: &Path, box_: [f64; 3], disc: Disc, print: &Print, mode: Mode, out: &Path) {
    let gray = image::open(scan)
        .unwrap_or_else(|e| panic!("cannot read {}: {e}", scan.display()))
        .to_luma8();
    let g = crop(&gray, box_);
    let mut sorted: Vec<u8> = g.as_raw().clone();
    sorted.sort_unstable();
    let (lo, hi) = (percentile(&sorted, 1.5), percentile(&sorted, 93.0));
    let mut discs: Vec<(&Disc, [f64; 3])> = vec![(&disc, rgb(print.accent))];
    discs.extend(print.more.iter().map(|(d, c)| (d, rgb(c))));
    // The light plate is lit from between the discs
    let n = discs.len() as f64;
    let cx = discs.iter().map(|(d, _)| d.x).sum::<f64>() / n;
    let cy = discs.iter().map(|(d, _)| d.y).sum::<f64>() / n;
    let mut img = RgbImage::new(W, H);
    for (px, py, p) in img.enumerate_pixels_mut() {
        let (x, y) = (f64::from(px), f64::from(py));
        let l = ((f64::from(g.get_pixel(px, py)[0]) - lo) / (hi - lo))
            .clamp(0.0, 1.0)
            .powf(1.25); // 0 ink, 1 paper
        let light = match mode {
            Mode::Light => 0.07 + 0.74 * (-((x - cx).hypot(y - cy) / 760.0).powf(2.2)).exp(),
            Mode::Dark => {
                let glow = |d: &Disc| {
                    0.62 * (-((x - d.x).hypot(y - d.y) / (d.r * 1.3).max(300.0)).powi(2)).exp()
                };
                (0.035 + discs.iter().map(|(d, _)| glow(d)).sum::<f64>()).min(0.7)
            }
        };
        let mut paper = PAPER.map(|c| c * light);
        if mode == Mode::Light {
            for (d, col) in &discs {
                let m = disc_mask(x, y, d);
                for k in 0..3 {
                    paper[k] = paper[k] * (1.0 - m) + col[k] * (0.34 + 0.62 * light) * m;
                }
            }
        }
        let mut c = [0, 1, 2].map(|k| INK[k] + (paper[k] - INK[k]) * l);
        // Two hair lines around every disc: its edge, in the accent on the dark plate, and one outside it
        for (d, col) in &discs {
            let dist = (x - d.x).hypot(y - d.y);
            let (edge, outer) = match mode {
                Mode::Dark => ((ring(dist, d.r, 1.6) * 0.92, *col), 0.27),
                Mode::Light => ((ring(dist, d.r, 2.2) * 0.92, LINE), 0.47),
            };
            let outer = ring(dist, d.r + 14.0, 1.0) * outer;
            for k in 0..3 {
                c[k] = c[k] * (1.0 - edge.0) + edge.1[k] * edge.0;
                c[k] = c[k] * (1.0 - outer) + LINE[k] * outer;
            }
        }
        *p = Rgb(c.map(|v| v.round().clamp(0.0, 255.0) as u8));
    }
    save(&img, out);
}

/// A whole scene that is taller than 16:9: the part `fit` (x0, y0, x1, y1 of the scan) set whole on a
/// 2560 by 1440 ground of ink, `place` = (centre x, height as a share of 1440), its edges fading into the ink
pub fn fitted(scan: &Path, fit: [f64; 4], place: [f64; 2], cache: &Path) -> PathBuf {
    let im = image::open(scan)
        .unwrap_or_else(|e| panic!("cannot read {}: {e}", scan.display()))
        .to_luma8();
    let (w, h) = (f64::from(im.width()), f64::from(im.height()));
    let (x0, y0) = ((fit[0] * w) as u32, (fit[1] * h) as u32);
    let part = imageops::crop_imm(
        &im,
        x0,
        y0,
        (fit[2] * w) as u32 - x0,
        (fit[3] * h) as u32 - y0,
    )
    .to_image();
    let ph = (f64::from(H) * place[1]) as u32;
    let pw = (f64::from(part.width()) * f64::from(ph) / f64::from(part.height())) as u32;
    let part = imageops::resize(&part, pw, ph, FilterType::Lanczos3);
    let mut ground = GrayImage::new(W, H);
    let (x, y) = (
        (place[0] - f64::from(pw) / 2.0) as i64,
        i64::from((H - ph) / 2),
    );
    for (px, py, p) in part.enumerate_pixels() {
        let edge = px.min(pw - 1 - px).min(py.min(ph - 1 - py));
        let mask = (f64::from(edge) / 120.0).clamp(0.0, 1.0).powf(1.5);
        let (gx, gy) = (x + i64::from(px), y + i64::from(py));
        if gx >= 0 && gx < i64::from(W) && gy >= 0 && gy < i64::from(H) {
            ground.put_pixel(gx as u32, gy as u32, Luma([(f64::from(p[0]) * mask) as u8]));
        }
    }
    let stem = scan.file_stem().and_then(|s| s.to_str()).unwrap_or("scan");
    let out = cache.join(format!("fitted-{stem}.png"));
    fs::create_dir_all(cache).expect("the engraving cache");
    ground.save(&out).expect("the fitted scan");
    out
}

fn f(v: &serde_json::Value) -> f64 {
    v.as_f64().expect("a number")
}

pub fn three(v: &serde_json::Value) -> [f64; 3] {
    let a = v.as_array().expect("three numbers");
    [f(&a[0]), f(&a[1]), f(&a[2])]
}

/// How the plate of an album is cut from its scan: the part `crop` (x0, y0, x1, y1 as shares of the
/// scan) holds the picture without its margins; of that, 16:9 is taken at `anchor` (0 keeps the left
/// or the top, 1 the right or the bottom); `grey` takes that share of its colour away. `smooth` takes
/// the grain of the paper and the stone out of a tonal print (a lithotint, an aquatint, a
/// mezzotint) and keeps its forms: it is the threshold of an edge-keeping filter, the variance (of
/// 0 to 1) below which a patch counts as grain. 0, for an etching of lines, leaves the plate as it is.
/// `turn` is how many quarter turns to the right a picture needs that lies on its side in the scan.
/// `beside` [left, right] is how much of the width stays beside a sheet that is upright: it is filled
/// with the plain sky of the sheet's own edge, and nothing is drawn there.
/// `mend` covers damage of the sheet (a rubbed spot, a hair), never a part of the drawing: each
/// [x, y, r, from x, from y] in pixels of the plate lays the plain sky from the second place over a disc.
/// `tone` is the treatment of a painting that keeps its colours (tone.rs) and takes the place of
/// `grey` and of the depth below.
pub struct Cut {
    pub crop: [f64; 4],
    pub anchor: [f64; 2],
    pub grey: f64,
    pub smooth: f64,
    pub turn: u64,
    pub beside: [f64; 2],
    pub mend: Vec<[f64; 5]>,
    pub tone: Option<Tone>,
}

/// How bright a plate of an album is on average, of 255: every plate is darkened to this, so glass
/// and text read alike on all of them
const DEPTH: f64 = 56.0;

/// The picture of an album's plate, filling the screen and greyed a little but still in its full
/// light, and the share of that light the plate keeps
fn cut_out(scan: &Path, cut: &Cut) -> (RgbImage, f64) {
    let scan_img = image::open(scan)
        .unwrap_or_else(|e| panic!("cannot read {}: {e}", scan.display()))
        .to_rgb8();
    let scan_img = match cut.turn % 4 {
        1 => imageops::rotate90(&scan_img),
        2 => imageops::rotate180(&scan_img),
        3 => imageops::rotate270(&scan_img),
        _ => scan_img,
    };
    let [left, right] = cut.beside.map(|b| (b * f64::from(W)).round() as u32);
    let wide = W - left - right;
    let (sw, sh) = (f64::from(scan_img.width()), f64::from(scan_img.height()));
    let [l, t, r, b] = cut.crop;
    let (mut x, mut y, mut w, mut h) = (l * sw, t * sh, (r - l) * sw, (b - t) * sh);
    let ratio = f64::from(wide) / f64::from(H);
    if w / h > ratio {
        x += (w - h * ratio) * cut.anchor[0];
        w = h * ratio;
    } else {
        y += (h - w / ratio) * cut.anchor[1];
        h = w / ratio;
    }
    let part = imageops::crop_imm(&scan_img, x as u32, y as u32, w as u32, h as u32).to_image();
    let part = imageops::resize(&part, wide, H, FilterType::Lanczos3);
    let mut img = with_sky_beside(part, left, right);
    cut.mend.iter().for_each(|m| mend(&mut img, *m));
    let mut sum = 0.0;
    for p in img.pixels_mut() {
        let c = p.0.map(f64::from);
        let lum = 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2];
        let c = c.map(|v| v + (lum - v) * cut.grey);
        sum += (c[0] + c[1] + c[2]) / 3.0;
        *p = Rgb(c.map(|v| v.round() as u8));
    }
    let mean = sum / f64::from(W * H);
    // A dark print keeps most of its light, a pale sheet loses most of it
    (img, (DEPTH / mean).clamp(0.3, 0.8))
}

/// All plates of all albums on one picture, a row for each album, for the README
pub fn sheet(src: &crate::Src, albums: &crate::albums::Albums, out: &Path) {
    const SMALL: [u32; 2] = [160, 90];
    const GAP: u32 = 4;
    let across = albums
        .albums
        .iter()
        .map(|a| a.plates.len())
        .max()
        .unwrap_or(0) as u32;
    let mut all = RgbImage::from_pixel(
        across * (SMALL[0] + GAP) - GAP,
        albums.albums.len() as u32 * (SMALL[1] + GAP) - GAP,
        Rgb([11, 10, 9]),
    );
    for (row, album) in albums.albums.iter().enumerate() {
        for (column, plate) in album.plates.iter().enumerate() {
            let file = src.root.join("wallpapers").join(&plate.file);
            let picture = image::open(&file)
                .unwrap_or_else(|e| panic!("{}: {e}", file.display()))
                .resize_to_fill(SMALL[0], SMALL[1], image::imageops::FilterType::Lanczos3)
                .to_rgb8();
            image::imageops::replace(
                &mut all,
                &picture,
                i64::from(column as u32 * (SMALL[0] + GAP)),
                i64::from(row as u32 * (SMALL[1] + GAP)),
            );
        }
    }
    save(&all, out);
}

/// Lays what stands around the second place over the disc around the first, with a soft edge
fn mend(img: &mut RgbImage, [x, y, r, from_x, from_y]: [f64; 5]) {
    let whole = img.clone();
    let reach = r as i32;
    for dy in -reach..=reach {
        for dx in -reach..=reach {
            let t = ((r - f64::from(dx).hypot(f64::from(dy))) / (0.4 * r)).clamp(0.0, 1.0);
            let at = |x: f64, y: f64| {
                let [x, y] = [x as i32 + dx, y as i32 + dy];
                (
                    x.clamp(0, W as i32 - 1) as u32,
                    y.clamp(0, H as i32 - 1) as u32,
                )
            };
            let (to, from) = (at(x, y), at(from_x, from_y));
            let [old, new] = [to, from].map(|(x, y)| whole.get_pixel(x, y).0.map(f64::from));
            let c = [0, 1, 2].map(|k| (old[k] + (new[k] - old[k]) * t).round() as u8);
            img.put_pixel(to.0, to.1, Rgb(c));
        }
    }
}

/// Over how many pixels a picture passes into the plain sky beside it
const SEAM: u32 = 60;

/// The picture with `left` and `right` pixels of plain sky beside it, into which its edges pass
fn with_sky_beside(part: RgbImage, left: u32, right: u32) -> RgbImage {
    if left + right == 0 {
        return part;
    }
    let last = part.width() - 1;
    let sides = [
        (left > 0).then(|| bare_sky(&part, 0)),
        (right > 0).then(|| bare_sky(&part, last + 1 - SEAM)),
    ];
    RgbImage::from_fn(W, H, |px, y| {
        let inside = f64::from(px) - f64::from(left);
        let at = inside.clamp(0.0, f64::from(last));
        let mut c = part.get_pixel(at as u32, y).0;
        for (sky, depth) in sides.iter().zip([inside, f64::from(last) - inside]) {
            // The nearer to the sky beside it, the more of its points are of that sky
            if let Some(sky) = sky
                && tone::chance(px, y, 3) >= depth / f64::from(SEAM)
            {
                let row = f64::from(y) + (tone::chance(px, y, 4) - 0.5) * 80.0;
                let row = &sky[row.clamp(0.0, f64::from(H - 1)) as usize];
                c = row[(tone::chance(px, y, 5) * (row.len() - 1) as f64) as usize];
            }
        }
        Rgb(c)
    })
}

/// The points of the bare sky of every line in the strip of a picture that begins at `from`, those of
/// the stars left out: strewn anew they give a sky with the grain of the sheet and nothing drawn on it
fn bare_sky(part: &RgbImage, from: u32) -> Vec<Vec<[u8; 3]>> {
    (0..H)
        .map(|y| {
            let mut line: Vec<[u8; 3]> = (from..from + SEAM)
                .map(|x| part.get_pixel(x, y).0)
                .collect();
            line.sort_by_key(|c| c.iter().map(|v| u32::from(*v)).sum::<u32>());
            line.truncate(line.len() * 9 / 10);
            line
        })
        .collect()
}

/// The plate of an album: the picture itself, filling the screen, greyed a little and darkened
pub fn plate(scan: &Path, cut: &Cut, out: &Path) {
    if let Some(tone) = &cut.tone {
        return toned_plate(&developed(scan, cut, tone), tone, out);
    }
    let (mut img, f) = cut_out(scan, cut);
    for p in img.pixels_mut() {
        *p = Rgb(p.0.map(|v| (f64::from(v) * f).round() as u8));
    }
    if cut.smooth > 0.0 {
        img = smoothed(&img, 6, cut.smooth);
    }
    save(&img, out);
}

/// The picture of a plate in the tones of its album, its grain taken out where it has a `smooth`
fn developed(scan: &Path, cut: &Cut, tone: &Tone) -> [Vec<f64>; 3] {
    let picture = tone.develop(&cut_out(scan, cut).0);
    if cut.smooth > 0.0 {
        let grey = greyed(&picture);
        picture.map(|c| guided(&c, &grey, [W as usize, H as usize], 6, cut.smooth))
    } else {
        picture
    }
}

fn greyed([r, g, b]: &[Vec<f64>; 3]) -> Vec<f64> {
    (0..r.len())
        .map(|i| brightness([r[i], g[i], b[i]]))
        .collect()
}

fn toned_plate(picture: &[Vec<f64>; 3], tone: &Tone, out: &Path) {
    let img = RgbImage::from_fn(W, H, |x, y| {
        let (i, grain) = ((y * W + x) as usize, tone.grain_at(x, y));
        Rgb([0, 1, 2].map(|k| ((picture[k][i] + grain) * 255.0).round().clamp(0.0, 255.0) as u8))
    });
    save(&img, out);
}

/// The grey of an album's plate, 0 to 1, as `plate` writes it but without the steps of eight bits:
/// what is drawn from it can be brightened again
pub fn grey(scan: &Path, cut: &Cut) -> Vec<f64> {
    if let Some(tone) = &cut.tone {
        return greyed(&developed(scan, cut, tone));
    }
    let (img, f) = cut_out(scan, cut);
    let grey: Vec<f64> = img
        .pixels()
        .map(|p| {
            let c = p.0.map(f64::from);
            (0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]) * f / 255.0
        })
        .collect();
    if cut.smooth > 0.0 {
        guided(&grey, &grey, [W as usize, H as usize], 6, cut.smooth)
    } else {
        grey
    }
}

/// The colours of an album's plate without its light: each channel over the brightness, 1 for grey,
/// and calmed over a few pixels, as the eye sees colour less sharply than light
pub fn hue(scan: &Path, cut: &Cut) -> [Vec<f64>; 3] {
    /// Keeps the hue of what is nearly black from running wild
    const FLOOR: f64 = 5.0;
    if let Some(tone) = &cut.tone {
        let picture = developed(scan, cut, tone);
        let (grey, floor) = (greyed(&picture), FLOOR / 255.0);
        return picture.map(|c| {
            let hue: Vec<f64> = c
                .iter()
                .zip(&grey)
                .map(|(v, g)| (v + floor) / (g + floor))
                .collect();
            window_mean(&hue, W as usize, H as usize, 2)
        });
    }
    let (img, _) = cut_out(scan, cut);
    [0, 1, 2].map(|k| {
        let channel: Vec<f64> = img
            .pixels()
            .map(|p| {
                let c = p.0.map(f64::from);
                let grey = 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
                (c[k] + FLOOR) / (grey + FLOOR)
            })
            .collect();
        window_mean(&channel, W as usize, H as usize, 2)
    })
}

/// The guided filter on a picture in colour, guided by its own brightness
fn smoothed(img: &RgbImage, r: u32, eps: f64) -> RgbImage {
    let size = [img.width() as usize, img.height() as usize];
    let ch = [0, 1, 2]
        .map(|k| -> Vec<f64> { img.pixels().map(|p| f64::from(p.0[k]) / 255.0).collect() });
    let g: Vec<f64> = (0..ch[0].len())
        .map(|i| 0.299 * ch[0][i] + 0.587 * ch[1][i] + 0.114 * ch[2][i])
        .collect();
    let done = ch.map(|p| guided(&p, &g, size, r as usize, eps));
    let mut out = RgbImage::new(img.width(), img.height());
    for (i, px) in out.pixels_mut().enumerate() {
        *px = Rgb([0, 1, 2].map(|k| (done[k][i] * 255.0).round().clamp(0.0, 255.0) as u8));
    }
    out
}

/// A guided filter (He, Sun, Tang), guided by the brightness `g`: in a window of `r` pixels
/// around each point, what varies less than `eps` (of 0 to 1, squared) is grain and is averaged
/// away, an edge or a line that varies more stays. It runs in O(n) on sums over the window.
pub fn guided(p: &[f64], g: &[f64], [w, h]: [usize; 2], r: usize, eps: f64) -> Vec<f64> {
    let mean = |v: &[f64]| window_mean(v, w, h, r);
    let product =
        |a: &[f64], b: &[f64]| -> Vec<f64> { a.iter().zip(b).map(|(a, b)| a * b).collect() };
    let (mg, mp) = (mean(g), mean(p));
    let (mgg, mgp) = (mean(&product(g, g)), mean(&product(g, p)));
    let a: Vec<f64> = (0..w * h)
        .map(|i| (mgp[i] - mg[i] * mp[i]) / (mgg[i] - mg[i] * mg[i] + eps))
        .collect();
    let b: Vec<f64> = (0..w * h).map(|i| mp[i] - a[i] * mg[i]).collect();
    let (ma, mb) = (mean(&a), mean(&b));
    (0..w * h).map(|i| ma[i] * g[i] + mb[i]).collect()
}

/// The mean of `v` over a square window of 2r + 1 around each point, shrunk at the edges
pub fn window_mean(v: &[f64], w: usize, h: usize, r: usize) -> Vec<f64> {
    // Sums over the rectangle from the corner to each point, one row and column more
    let mut sum = vec![0.0; (w + 1) * (h + 1)];
    for y in 0..h {
        let mut row = 0.0;
        for x in 0..w {
            row += v[y * w + x];
            sum[(y + 1) * (w + 1) + x + 1] = sum[y * (w + 1) + x + 1] + row;
        }
    }
    let mut out = vec![0.0; w * h];
    for y in 0..h {
        let (y0, y1) = (y.saturating_sub(r), (y + r + 1).min(h));
        for x in 0..w {
            let (x0, x1) = (x.saturating_sub(r), (x + r + 1).min(w));
            let s = sum[y1 * (w + 1) + x1] - sum[y0 * (w + 1) + x1] - sum[y1 * (w + 1) + x0]
                + sum[y0 * (w + 1) + x0];
            out[y * w + x] = s / ((y1 - y0) * (x1 - x0)) as f64;
        }
    }
    out
}

fn save(img: &RgbImage, out: &Path) {
    if let Some(dir) = out.parent() {
        fs::create_dir_all(dir).expect("the wallpaper folder");
    }
    let file = BufWriter::new(
        fs::File::create(out).unwrap_or_else(|e| panic!("cannot write {}: {e}", out.display())),
    );
    image::codecs::jpeg::JpegEncoder::new_with_quality(file, 84)
        .encode_image(img)
        .expect("a JPEG");
}

/// strixui wallpapers [name ...]: remakes the plates in src/wallpapers/, of the albums named or of all
pub fn remake(src: &crate::Src, albums: &crate::albums::Albums, names: &[String]) {
    let cache = src.repo.join("build/engravings");
    for n in names {
        assert!(
            albums.albums.iter().any(|a| a.id == *n),
            "there is no album {n}"
        );
    }
    for (album, p) in albums.plates() {
        if !names.is_empty() && !names.contains(&album.id) {
            continue;
        }
        let out = src.root.join("wallpapers").join(&p.file);
        plate(&fetch(&cache, &src.repo, &p.source), &p.cut, &out);
        println!(
            "{}  {} bytes  ({})",
            p.file,
            fs::metadata(&out).map(|m| m.len()).unwrap_or(0),
            p.credit
        );
    }
}
